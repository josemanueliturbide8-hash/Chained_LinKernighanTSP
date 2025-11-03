module Utils

using DelimitedFiles

"""
Lee una matriz de distancias desde un archivo CSV.
El archivo debe contener una matriz cuadrada de números.
"""
function read_distance_matrix(filename)
    return readdlm(filename, ',', Float64)
end

export read_distance_matrix

end # module