# ======================================================================
# Agrega un identificador consecutivo a la base de víctimas de la FGJ CDMX y la exporta.
#
# Entradas: datos/victimasFGJ_acumulado_2024_04.csv
# Salidas: resultados/victimasFGJ_acumulado_abr2024.csv
# Paquetes: openxlsx, readr, tidyverse
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

library(tidyverse)
library(readr)
library(openxlsx)

# Cargar base de datos 
VictimasFGJ <- read_csv("datos/victimasFGJ_acumulado_2024_04.csv")

# Crear id único - consecutivo
n <- length(VictimasFGJ$anio_inicio)
ID <- seq(1, n, 1)

# Imputar variable ID a base de datos
VictimasFGJ$ID <- ID

# Exportar en excel
write.csv(VictimasFGJ, "resultados/victimasFGJ_acumulado_abr2024.csv")
