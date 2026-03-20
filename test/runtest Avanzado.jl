using Irace
using RCall
using Test

function ejemplo_avanzado()
    parameters_table = """
    param_x "" i (0, 100)
    param_y "" r (0.0, 10.0)
    """

    # Definimos la función de forma que todas las variables sean internas
    function mi_evaluador_con_tiempo(experiment, scenario)
        # 1. Extraer configuración
        conf = experiment[:configuration]
        
        # 2. Iniciar tiempo (Usamos time() directamente adentro)
        t_start = time() 
        
        # 3. Obtener valores de los parámetros
        # Usamos rcopy para asegurar que son tipos nativos de Julia
        x = rcopy(conf[:param_x])[1]
        y = rcopy(conf[:param_y])[1]
        
        # 4. Cálculo del costo
        # Simulamos una pequeña espera para que el tiempo sea > 0
        sleep(0.001)
        valor_costo = (x - 10.0)^2 + (y - 2.5)^2 + 0.2
        
        # 5. Finalizar tiempo
        t_end = time()
        duracion = t_end - t_start
        
        # IMPORTANTE: Para que Irace acepte tiempo y costo, 
        # debemos devolver un Dict con símbolos que R entienda como nombres de lista.
        return Dict(:cost => valor_costo, :time => duracion)
    end

    # Ruta para el log (asegúrate de que la carpeta exista)
    ruta_log = joinpath(pwd(), "ejecucion_resultados.Rdata")

    scenario = Dict(
        :targetRunner   => mi_evaluador_con_tiempo,
        :instances      => collect(1:5),
        :maxExperiments => 10000,
        :logFile        => ruta_log
    )

    println(">>> Guardando log en: $ruta_log")
    
    try
        # Validar el escenario
        Irace.checkIraceScenario(scenario, parameters_table)
        
        println(">>> Iniciando optimización...")
        tuned_confs = Irace.irace(scenario, parameters_table)
        
        return tuned_confs, ruta_log
    catch e
        @error "Error en la ejecución de Irace" exception=e
        rethrow(e)
    end
end

# Ejecutar
resultado, log_path = ejemplo_avanzado()