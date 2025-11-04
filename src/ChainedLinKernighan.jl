module ChainedLinKernighan

include("LinKernighan2.jl")
using .LinKernighanFull
using Random, Printf, Plots

#Implementación del algoritmo Chained Lin–Kernighan.
function chained_lin_kernighan(dist::Matrix{Float64};
        chains::Int=20,
        perturb_strength::Float64=0.2,
        verbose::Bool=true,
        plot_progress::Bool=true)

    n_nodos = size(dist, 1)
    # Tour inicial aleatorio
    tour_actual = shuffle(1:n_nodos)
    # Use LinKernighanFull.tour_cost(dist_matrix, path) (signature from LinKernighan2.jl)
    costo_actual = LinKernighanFull.costo_tour(dist, tour_actual)

    mejor_tour = copy(tour_actual)
    mejor_costo = costo_actual

    verbose && println("Inicialización: costo = ", mejor_costo)
    costos = Float64[]

    for cadena in 1:chains
    # Aplicar Lin-Kernighan clásico
    resultado = LinKernighanFull.lin_kernighan_completo(dist; max_ks=300)
    tour_mejorado, costo_mejorado = resultado.camino, resultado.costo

        if costo_mejorado < mejor_costo
            mejor_tour, mejor_costo = tour_mejorado, costo_mejorado
            verbose && @printf("[Cadena %02d] LK mejoró costo a %.3f\n", cadena, mejor_costo)
        end

        push!(costos, mejor_costo)

        #Condicion de perturbación
        if use_double_bridge
            tour_actual = double_bridge_kick(mejor_tour)
        else
            tour_actual = perturb_tour(mejor_tour, perturb_strength)
        end
        
            costo_actual = LinKernighanFull.costo_tour(dist, tour_actual)
    end

    verbose && println("\nCosto final encadenado: ", mejor_costo)

    # Guardar resultados 
    results_dir = joinpath(@__DIR__, "..", "results")
    mkpath(results_dir) 

    open(joinpath(results_dir, "chained_tour.txt"), "w") do io
        println(io, "Tour encadenado final: ", mejor_tour)
        println(io, "Costo total: ", mejor_costo)
    end

    if plot_progress
       plot(costos, lw=2, xlabel="Cadena", ylabel="Costo mínimo",
           title="Convergencia del Chained Lin–Kernighan", legend=false)
       savefig(joinpath(results_dir, "chained_convergence.png"))
    end

    #Graficar tour final ---
    function plot_tour(tour::Vector{Int}; coords::Union{Nothing,AbstractMatrix}=nothing, fname::String)
        n_nodos = length(tour)
        if coords === nothing
            angles = collect(range(0, 2π, length=n_nodos+1))[1:n_nodos]
            xs = cos.(angles)
            ys = sin.(angles)
        else
            # coordenadas dadas
            xs = coords[:,1]
            ys = coords[:,2]
        end

        # Ordenar puntos según el tour y cerrar el bucle
    x_tour = [xs[i] for i in tour]
    y_tour = [ys[i] for i in tour]
    push!(x_tour, x_tour[1])
    push!(y_tour, y_tour[1])

    plt = plot(x_tour, y_tour, lw=2, marker=:circle, markersize=6, legend=false,
           title="Tour final", xlabel="x", ylabel="y")
        # Anotar nodos con sus índices
        for (i, idx) in enumerate(tour)
            annotate!(plt, x_tour[i], y_tour[i], text(string(idx), :left, 8))
        end

        
        # tour y incluyendo el punto de cierre al final, así que omitir el punto repetido final
        x_tour_sin_cierre = x_tour[1:end-1]
        y_tour_sin_cierre = y_tour[1:end-1]
        sx, sy = x_tour_sin_cierre[1], y_tour_sin_cierre[1]
        ex, ey = x_tour_sin_cierre[end], y_tour_sin_cierre[end]
        scatter!(plt, [sx], [sy], marker=:star5, markersize=12, color=:green)
        scatter!(plt, [ex], [ey], marker=:diamond, markersize=10, color=:red)
        annotate!(plt, sx, sy, text("Inicio", :left, 10, :green))
        annotate!(plt, ex, ey, text("Fin", :left, 10, :red))
        savefig(plt, fname)
    end

    # Guardar plot del tour final
    try
        plot_tour(mejor_tour; coords=nothing, fname=joinpath(results_dir, "chained_tour_grafica.png"))
    catch e
        @warn "No se pudo graficar el tour:" exception=(e, catch_backtrace())
    end

    return mejor_tour, mejor_costo
end


"Perturba un tour eliminando un porcentaje de nodos y reinsertándolos aleatoriamente."
function perturb_tour(tour::Vector{Int}, strength::Float64)
    n_nodos = length(tour)
    m = max(2, Int(round(strength * n_nodos)))

    idx_eliminar = randperm(n_nodos)[1:m]
    restantes = [tour[i] for i in 1:n_nodos if !(i in idx_eliminar)]
    eliminados = tour[idx_eliminar]

    # Reinsertar en posiciones aleatorias
    for ciudad in eliminados
        # If `restantes` is empty, insert at position 1. Use max(1, length(...)) to avoid rand(1:0).
        posicion = rand(1:max(1, length(restantes)))
        insert!(restantes, posicion, ciudad)
    end
    return restantes
end


export chained_lin_kernighan

end 
