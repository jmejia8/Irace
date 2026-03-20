module Irace

using RCall

# Se carga la librería una sola vez al inicializar el módulo
function __init__()
    R"library(irace)"
end

"""
Función interna para centralizar la creación del objeto scenario con parámetros.
"""
# Construir el scenario s
function _build_scenario(scenario, parameters)
    # Permite que 'parameters' sea un String o un objeto ya procesado de R
    params_obj = (parameters isa String) ? R"readParameters(text = $parameters)" : parameters
    
    R"""
    sce <- $scenario
    sce$parameters <- $params_obj
    """
    return R"sce"
end

function checkIraceScenario(scenario, parameters)
    sce = _build_scenario(scenario, parameters)
    R"checkIraceScenario(scenario = $sce)"
end

function irace(scenario, parameters)
    sce = _build_scenario(scenario, parameters)
    # Ejecución de la optimización
    R"tuned_confs <- irace(scenario = $sce)"
    return RCall.rcopy(R"tuned_confs")
end

function readParameters(text)
    R"""
    res <- readParameters(text = $text)
    """
    return RCall.rcopy(R"res")
end

function configurations_print(tuned_confs)
    R"configurations_print($tuned_confs)"
end

end # module