module LinKernighanFull

using Random


#Representa un tour (ruta cerrada) con su costo asociado.

struct Recorrido
    camino::Vector{Int}
    costo::Float64
end
Recorrido(camino, costo) = Recorrido(camino, Float64(costo))

mutable struct EstadoLK
    nodos_t::Vector{Int}
    aristas_x::Vector{Tuple{Int,Int}}
    aristas_y::Vector{Tuple{Int,Int}}
    ganancias::Vector{Float64}
    G::Vector{Float64}
end
EstadoLK() = EstadoLK(Int[], Tuple{Int,Int}[], Tuple{Int,Int}[], Float64[], Float64[])


#Cálculo del costo total de un tour cerrado según la matriz de distancias.

function costo_tour(dist_matrix, camino)
    costo = 0.0
    n_nodos = length(camino)
    for i in 1:n_nodos
        j = i % n_nodos + 1
        costo += dist_matrix[camino[i], camino[j]]
    end
    return costo
end

#Genera un tour aleatorio inicial(sirve para el paso 1).
function generar_recorrido_aleatorio(n)
    recorrido = collect(1:n)
    shuffle!(recorrido)
    return recorrido
end

#Esta funcion "Verifica si (u,v) es una arista del tour actual."
function es_arista_tour(recorrido, u, v)
    n_nodos = length(recorrido)
    for i in 1:n_nodos
        j = i % n_nodos + 1
        if (recorrido[i] == u && recorrido[j] == v) || (recorrido[i] == v && recorrido[j] == u)
            return true
        end
    end
    return false
end

#Aqui se obtienen las dos aristas adyacentes a un nodo.
function obtener_aristas_adyacentes(recorrido, node_idx)
    n_nodos = length(recorrido)
    nodo = recorrido[node_idx]
    idx_prev = node_idx == 1 ? n_nodos : node_idx - 1
    idx_sig = node_idx == n_nodos ? 1 : node_idx + 1
    return [(nodo, recorrido[idx_prev]), (nodo, recorrido[idx_sig])]
end

#Aqui se obtienen las dos aristas adyacentes a un nodo.
otro_extremo_arista(aristas, node) = aristas[1] == node ? aristas[2] : aristas[1]

#Esta función realiza la construcción recursiva de secuencias de intercambios.
function construir_secuencia(recorrido, dist_matrix, state, G_inicio, k_inicio, depth=2; max_depth=10)
    
    
    if depth > max_depth
        return G_inicio, k_inicio, false
    end

    indice = depth
    mejor = false
    nodo_actual = state.nodos_t[end]

    # === 4(a) Determinar xᵢ a partir de yᵢ₋₁ ===
    x_i = determinar_xi(recorrido, state, nodo_actual)
    if x_i === nothing
        return G_inicio, k_inicio, false
    end
    nodo_siguiente = otro_extremo_arista(x_i, nodo_actual)

    # Guardar estado previo.
    estado_guardado = deepcopy(state)

    # Actualizar estado con xᵢ y tᵢ₊₁
    push!(state.aristas_x, x_i)
    push!(state.nodos_t, nodo_siguiente)

    #4(b) Buscar candidatos para yᵢ
    candidatos_yi = encontrar_candidatos_yi(recorrido, state, nodo_siguiente, dist_matrix)

    for y_i in candidatos_yi
        #4(c) Verificar disjunción
        if !aristas_disjuntas(state, x_i, y_i)
            continue
        end

        # Calcular ganancia parcial gᵢ y acumulada Gᵢ
        g_i = dist_matrix[x_i[1], x_i[2]] - dist_matrix[y_i[1], y_i[2]]
        G_i = state.G[end] + g_i

        #4(d) Criterio de ganancia positiva
        if G_i <= 0
            continue
        end

        #4(e) Verificar factibilidad
        if !verificar_factibilidad(recorrido, state, y_i)
            continue
        end

        # Actualizar estado temporal
        push!(state.aristas_y, y_i)
        push!(state.ganancias, g_i)
        push!(state.G, G_i)
        #El comando push! añade el elemento y_i al final del vector state.y_aristass, actualizando así el estado con la nueva arista añadida.

        #4(f) Intentar cerrar el tour y mejorar G*
    gp = verificar_cierre_ganancia(recorrido, state, dist_matrix, x_i, G_i)
        if gp > G_inicio
            G_inicio = gp
            k_inicio = indice
            mejor = true
            println("    Mejora al cerrar en i=$indice: G* = $G_inicio")
        end

        # La llamada recursiva para extender la secuencia
        G_inicio_rec, k_inicio_rec, mejor_rec = construir_secuencia(
            recorrido, dist_matrix, state, G_inicio, k_inicio, depth+1, max_depth=max_depth)

        if G_inicio_rec > G_inicio
            G_inicio = G_inicio_rec
            k_inicio = k_inicio_rec
            mejor = true
        end

        # Backtracking: eliminar yᵢ antes de probar otro candidato
    pop!(state.aristas_y)
    pop!(state.ganancias)
    pop!(state.G)
    end

    # Restaurar estado original
    state.nodos_t = estado_guardado.nodos_t
    state.aristas_x = estado_guardado.aristas_x
    state.aristas_y = estado_guardado.aristas_y
    state.ganancias = estado_guardado.ganancias
    state.G = estado_guardado.G

    return G_inicio, k_inicio, mejor
end


#Determina xᵢ: arista del recorrido que comparte un extremo con yᵢ₋₁.
function determinar_xi(recorrido, state, nodo_actual)
    n_nodos = length(recorrido)
    candidatos = []
    for i in 1:n_nodos
        j = i % n_nodos + 1
        aristas = (recorrido[i], recorrido[j])
        if (recorrido[i] == nodo_actual || recorrido[j] == nodo_actual) &&
           !(aristas in state.aristas_x) && !(reverse(aristas) in state.aristas_x) &&
           !(aristas in state.aristas_y) && !(reverse(aristas) in state.aristas_y)
            push!(candidatos, aristas)
        end
    end
    return isempty(candidatos) ? nothing : first(candidatos)
end

#Función para encontrar candidatos para yᵢ para nodos no adyacentes y no repetidos.
function encontrar_candidatos_yi(recorrido, state, nodo_actual, dist_matrix)
    n_nodos = size(dist_matrix, 1)
    candidatos = []
    for nodo_seleccion in 1:n_nodos
        if nodo_seleccion == nodo_actual ||
           nodo_seleccion in state.nodos_t ||
           es_arista_tour(recorrido, nodo_actual, nodo_seleccion)
            continue
        end
        y_i = (nodo_actual, nodo_seleccion)
        if !(y_i in state.aristas_y) && !(reverse(y_i) in state.aristas_y) &&
           !(y_i in state.aristas_x) && !(reverse(y_i) in state.aristas_x)
            push!(candidatos, y_i)
        end
    end
    sort!(candidatos, by=aristas -> dist_matrix[aristas[1], aristas[2]])
    return candidatos
end

#Aqui se verifica que xᵢ y yᵢ sean disjuntos de aristas previas.
function aristas_disjuntas(state, x_i, y_i)
    aristas_totales = vcat(state.aristas_x, state.aristas_y)
    return !(x_i in aristas_totales) && !(reverse(x_i) in aristas_totales) &&
           !(y_i in aristas_totales) && !(reverse(y_i) in aristas_totales)
end

#Se verifica que no se exceda el tamaño del recorrido.
verificar_factibilidad(recorrido, state, y_i) = length(state.nodos_t) < length(recorrido)

#Se comprueba si cerrar el recorrido produce ganancia adicional positiva.
function verificar_cierre_ganancia(recorrido, state, dist_matrix, x_i, G_i)
    nodo_actual = state.nodos_t[end]
    t1 = state.nodos_t[1]
    cerrar_arista = (nodo_actual, t1)
    if !es_arista_tour(recorrido, nodo_actual, t1) &&
       !(cerrar_arista in state.aristas_y) && !(reverse(cerrar_arista) in state.aristas_y) &&
       !(cerrar_arista in state.aristas_x) && !(reverse(cerrar_arista) in state.aristas_x)
        g_close = dist_matrix[x_i[1], x_i[2]] - dist_matrix[nodo_actual, t1]
        gp = G_i + g_close
        return gp > 0 ? gp : -Inf
    end
    return -Inf
end


#Implementación completa del algoritmo Lin–Kernighan.

function lin_kernighan_completo(dist_matrix; max_ks=50, max_depth=5)
    n = size(dist_matrix, 1)

    #Paso 1: Tour inicial
    #Se genera el tour inicial aleatorio y se calcula su costo.
    #El tour se genera de manera aleatoria como lo indica el algoritmo.
    tour_actual = generar_recorrido_aleatorio(n)
    costo_actual = costo_tour(dist_matrix, tour_actual)
    println("Tour inicial: $tour_actual")
    println("Costo inicial: $costo_actual")

    k = 0
    best_tour = copy(tour_actual)
    best_cost = costo_actual

    while k < max_ks
        k += 1
        println("\nIteración $k")

        mejora = false
        G_inicio = 0.0
        k_inicio = 0

        # Paso 2 Seleccionar t₁ y aristas adyacentes x₁
        for t1_idx in 1:n
            t1 = tour_actual[t1_idx]
            x1_candidatos = obtener_aristas_adyacentes(tour_actual, t1_idx)
            for x1 in x1_candidatos
                t2 = otro_extremo_arista(x1, t1)

                # Paso 3: Buscar y₁ con g₁ > 0 
                for t3 in 1:n
                    if t3 == t1 || t3 == t2 || es_arista_tour(tour_actual, t2, t3)
                        continue
                    end
                    g1 = dist_matrix[t1, t2] - dist_matrix[t2, t3]
                    if g1 > 0
                        println("t1=$t1, x1=$x1, y1=(t2,t3)=($t2,$t3), g1=$g1")

                        # Inicializar estado
                        state = EstadoLK()
                        push!(state.nodos_t, t1, t2, t3)
                        push!(state.aristas_x, x1)
                        push!(state.aristas_y, (t2, t3))
                        push!(state.ganancias, g1)
                        push!(state.G, g1)

                        # Paso 4: Construcción recursiva
                        G_inicio_seq, k_inicio_seq, _ = construir_secuencia(
                            tour_actual, dist_matrix, state, G_inicio, k_inicio, 2, max_depth=max_depth)

                        if G_inicio_seq > G_inicio
                            G_inicio = G_inicio_seq
                            k_inicio = k_inicio_seq
                            mejora = true
                        end
                    end
                end
                if mejora; break; end
            end
            if mejora; break; end
        end

        # Paso 5: Aplicar la mejor mejora
        if mejora && G_inicio > 0
            println("Mejora encontrada: G* = $G_inicio")
            # Aquí podría aplicarse físicamente la secuencia al tour
            break
        else
            println("No se encontraron mejoras en esta iteración")
            break
        end
    end

    return Recorrido(best_tour, best_cost)
end

export Recorrido, EstadoLK, lin_kernighan_completo, costo_tour

end # module
