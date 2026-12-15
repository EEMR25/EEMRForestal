# Carpeta raíz donde se crearán las subcarpetas
carpeta_raiz <- "C:/Users/eredm/Desktop/CentroGeo/IV/Hidrog/mes"

# Crear carpeta raíz si no existe
if (!dir.exists(carpeta_raiz)) {
  dir.create(carpeta_raiz, recursive = TRUE)
  message("Carpeta raíz creada: ", carpeta_raiz)
}

# Vector con los estados
estado <- c("ags","bc","bcs","camp","coah","col","chis","chih","df","dgo",
            "gto","gro","hgo","jal","mex","mich","mor","nay","nl","oax",
            "pue","qro","qroo","slp","sin","son","tab","tamps","tlax","ver","yuc","zac")

# Crear subcarpetas
for (edo in estado) {
  ruta <- file.path(carpeta_raiz, edo)
  dir.create(ruta, showWarnings = FALSE, recursive = TRUE)
  message("Carpeta creada: ", ruta)
}
