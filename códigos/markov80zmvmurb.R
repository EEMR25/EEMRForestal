# Instalar paquetes si no están instalados
if(!require(terra)) install.packages("terra")
if(!require(markovchain)) install.packages("markovchain")

library(terra)
library(markovchain)
library(raster)

# 1. Cargar mapas raster
mapa_t1 <- raster("C:/Users/eredm/Desktop/Trabajo/ZMVM/entregables/mapas_130625b/01_Huella urbana/mrkv/markov85madduno.tif")  # año más reciente
mapa_t2 <- raster("C:/Users/eredm/Desktop/Trabajo/ZMVM/entregables/mapas_130625b/01_Huella urbana/mrkv/mrkv90adduno.tif")  # año anterior

# 2. Asegurar que mapa_t2 tenga la misma resolución y extensión que mapa_t1 
mapa_t2 <- resample(mapa_t2, mapa_t1, method = "near")

# 3. Extraer valores raster
valores_t1 <- values(mapa_t1)
valores_t2 <- values(mapa_t2)

# 4. Filtrar valores no NA en ambos mapas
idx_valido <- !is.na(valores_t1) & !is.na(valores_t2)
v1 <- valores_t1[idx_valido]
v2 <- valores_t2[idx_valido]

# 5. Crear tabla de transición (frecuencias)
tabla_transicion <- table(v1, v2)
print("Tabla de transición (frecuencias):")
print(tabla_transicion)

# 6. Calcular matriz de probabilidad de transición (normalizada por filas)
matriz_prob <- prop.table(tabla_transicion, margin = 1)

# 7. Convertir tabla a matriz
m_prob <- matrix(data = matriz_prob,
                 nrow = length(rownames(matriz_prob)),
                 ncol = length(colnames(matriz_prob)),
                 byrow = FALSE)

rownames(m_prob) <- rownames(matriz_prob)
colnames(m_prob) <- colnames(matriz_prob)

# Mostrar info para verificar
print("Clase de matriz_prob:")
print(class(matriz_prob))
print("Matriz de transición (probabilidades):")
print(matriz_prob)
print("Estados (filas):")
print(rownames(matriz_prob))
print("Estados (columnas):")
print(colnames(matriz_prob))

# 8. Crear objeto cadena de Markov
mc <- new("markovchain", states = rownames(m_prob), transitionMatrix = m_prob)
print(summary(mc))

n_años <- 5
mc_n <- mc ^ n_años
matriz_n_años <- mc_n@transitionMatrix    # ← matriz pura

estados <- colnames(matriz_n_años)
v1_chr <- as.character(v1)

simula_estado <- function(estado_actual) {
  prob <- matriz_n_años[estado_actual, ]
  sample(estados, size = 1, prob = prob)
}

simulado <- sapply(v1_chr, simula_estado)

# 12. Crear raster simulado con valores originales y simulados
mapa_simulado <- rast(mapa_t1)
values(mapa_simulado)[idx_valido] <- as.numeric(simulado)
values(mapa_simulado)[!idx_valido] <- NA

# 13. Guardar raster simulado en disco
writeRaster(mapa_simulado, "C:/Users/eredm/Desktop/Trabajo/ZMVM/entregables/mapas_130625b/01_Huella urbana/mrkv/mrkv80.tif", overwrite = TRUE)

# 14. Visualizar mapa simulado
plot(mapa_simulado, main = paste("Mapa simulado a", n_años, "años"))
