### NOTA, PARA CORRER ESTO ES necesario TENR INSTALADOS:
# RCall en Julia
# Irace en R

using Irace
using Test
using RCall

function ejemplo_explicado()
    # --- PARTE A: Definición de los parámetros ---
    # Aquí defines qué quieres que Irace "adivine". 
    # 'i' es entero, 'r' es real (decimal).
    parameters_table = """
    param_x "" i (0, 100)
    param_y "" r (0.0, 10.0)
    """

    # --- PARTE B: El Corazón (Target Runner) ---
    # Esta función la ejecutará R, pero el código vive en Julia.
    function mi_evaluador(experiment, scenario)
        # 1. Extraemos la configuración que Irace propone probar
        configuration = experiment[:configuration]
        
        # 2. Pasamos los valores de R a Julia usando rcopy
        # [1] es necesario porque R siempre devuelve vectores
        x = rcopy(configuration[:param_x])[1]
        y = rcopy(configuration[:param_y])[1]
        
        # 3. Calculamos el "costo" (lo que queremos minimizar)
        # Entre menor sea el resultado, mejor es la configuración para Irace
        costo = (x - 10)^2 + (y - 2.5)^2 + 0.5
        
        # 4. Devolvemos el resultado en un Diccionario
        return Dict(:cost => costo)
    end

    # --- PARTE C: El Escenario ---
    # Aquí es donde ocurre la "magia" del nuevo Irace
    scenario = Dict(
        :targetRunner   => mi_evaluador,   # Pasamos la función de Julia
        :instances      => collect(1:5),   # 5 "problemas" diferentes para probar
        :maxExperiments => 10000,            # Presupuesto total de intentos
        :logFile        => ""              # No guardar log en disco por ahora
    )

    # --- PARTE D: Ejecución ---
    println(">>> Validando que los parámetros entren al escenario...")
    # Aquí el módulo mete 'parameters_table' dentro de 'scenario'
    Irace.checkIraceScenario(scenario, parameters_table)

    println(">>> Buscando la mejor configuración...")
    # 'tuned_confs' será un DataFrame con los mejores resultados
    resultado = Irace.irace(scenario, parameters_table)

    return resultado
end

# Ejecutamos
mejores_configs = ejemplo_explicado()

