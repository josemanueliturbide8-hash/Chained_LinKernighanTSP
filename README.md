# Chained Lin–Kernighan TSP

Breve README para ejecutar y entender el proyecto.

## Resumen
Este repositorio contiene una implementación del algoritmo Chained Lin–Kernighan para el Problema del Viajante (TSP). Hay dos modos de uso:

- `csv` (por defecto): lee una matriz de distancias desde `data/tsp10.csv`.
- `random`: genera una matriz simétrica 20×20 con distancias aleatorias en el rango [0,100].

La ejecución realiza múltiples encadenamientos de Lin–Kernighan y guarda resultados (tour final, coste y gráficas) en la carpeta `results/`.

## Requisitos
- Julia 1.x (probado con 1.11)
- Paquetes: `Plots` (si no está instalado, instálalo desde el REPL con `] add Plots`).

Si tienes un `Project.toml` y `Manifest.toml`, usa:

```powershell
julia --project=. -e "using Pkg; Pkg.instantiate()"
```

o bien, en el REPL:

```julia
] activate .
] instantiate
```

## Cómo ejecutar
Abre una terminal (PowerShell en Windows) en la raíz del proyecto y usa:

- Usar el dataset CSV (por defecto):

```powershell
julia --project=. src/ejecutable.jl
```

- Escenario aleatorio (20 ciudades, distancias en [0,100]):

```powershell
julia --project=. src/ejecutable.jl random
```

El script ejecuta N_RUNS independientes (por defecto 5) y guarda un resumen en `results/experiment_summary_<scenario>.txt`.

## Archivos de salida
- `results/chained_tour.txt` — tour final y coste total (última ejecución que guardó resultados).
- `results/chained_convergence.png` — gráfica de convergencia del coste mínimo por cadena.
- `results/chained_tour_grafica.png` — plot del tour final (si la librería de gráficos funciona en tu entorno).
- `results/experiment_summary_<scenario>.txt` — (cuando se ejecutan N_RUNS) resumen con coste medio y tiempo medio por ejecución.

## Parámetros útiles
- `chains`: número de cadenas que ejecuta el encadenamiento (actualmente fijo dentro del script, puedes modificar `src/ejecutable.jl` o pasar como argumento si lo amplías).
- `perturb_strength`: fracción de nodos perturbados en la perturbación aleatoria (valor entre 0 y 1). Está pasado por defecto en el script a 0.3.
- `N_RUNS`: número de ejecuciones independientes; por defecto 5 en `src/ejecutable.jl`.

Si quieres reproducibilidad exacta, añade `Random.seed!(<semilla>)` al principio de `src/ejecutable.jl` o dentro del bucle por ejecución (por ejemplo usar la semilla `seed + run` para variación controlada).

## Interpretación rápida de resultados (sugerencia de informe)
- Ejecuta al menos 5 repeticiones en el escenario `random` (20 ciudades) y recoge:
  - `Costo total promedio` de la mejor ruta (media de `best_costs`).
  - `Tiempo de cómputo promedio` (media de tiempos medidos por ejecución).

- Observaciones típicas: el coste suele reducirse rápidamente en las primeras cadenas y luego estabilizarse (óptimo local). Baja dispersión entre ejecuciones indica estabilidad frente a perturbaciones.

## Posibles mejoras
- Exponer parámetros por línea de comandos (chains, perturb_strength, N_RUNS).
- Guardar curvas de convergencia por ejecución para estudiar varianza.
- Añadir tests unitarios y un `Project.toml` con dependencias pinneadas.

## Contacto
Para cualquier duda sobre el uso o si quieres que automatice más opciones de experimentación, dímelo y lo preparo.
