using Irace
using Test
using RCall

function test_irace_julia()
    println(">>> Iniciando prueba de integración Julia-Irace...")

    parameters_table = """
    mean "" i (0, 5000)
    var  "" r (0, 10)
    """

    # 1. Definimos la función de Julia normalmente.
    # RCall se encarga de envolverla para que R la entienda al pasarla en el Dict.
    function target_runner_julia(experiment, scenario)
        # experiment es un RObject que se comporta como un Dict en Julia
        conf = experiment[:configuration]
        
        # Extraemos los valores. Usamos rcopy para asegurar tipos de Julia.
        m = rcopy(conf[:mean])[1]
        v = rcopy(conf[:var])[1]
        
        cost_value = m + (v * rand())
        
        # Devolvemos un Dict que R interpretará como list(cost = ...)
        return Dict(:cost => cost_value)
    end

    # 2. Creamos el escenario.
    # Al pasar target_runner_julia aquí, RCall crea el puente automáticamente.
    scenario = Dict(
        :targetRunner   => target_runner_julia,
        :instances      => collect(1:10),
        :maxExperiments => 200, 
        :logFile        => ""
    )

    try
        println("--------------------------------------------------")
        println("PASO 1: Validando escenario...")
        # Invocamos la validación del módulo corregido
        Irace.checkIraceScenario(scenario, parameters_table)
        
        println("\nPASO 2: Ejecutando irace...")
        tuned_confs = Irace.irace(scenario, parameters_table)
        
        println("\nPASO 3: Resultados obtenidos:")
        Irace.configurations_print(tuned_confs)
        println("--------------------------------------------------")
        
        return !isempty(tuned_confs)
    catch e
        @error "Error detectado en la integración" exception=e
        return false
    end
end

@test test_irace_julia()