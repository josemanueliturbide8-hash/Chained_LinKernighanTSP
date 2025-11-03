include("ChainedLinKernighan.jl")
include("Utils.jl")
using .ChainedLinKernighan
using .Utils: read_distance_matrix

dist = read_distance_matrix("data/tsp10.csv")

best_tour, best_cost = ChainedLinKernighan.chained_lin_kernighan(dist; chains=15, perturb_strength=0.3)
println("Tour final: ", best_tour)
println("Costo total: ", best_cost)
