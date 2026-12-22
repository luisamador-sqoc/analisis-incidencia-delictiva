# ======================================================================
# Filtra víctimas de la alcaldía Cuauhtémoc en colonias que inician con "HI" (Hipódromo), 2023 y 2024.
#
# Entradas: datos/victimasFGJ_acumulado_2024_05.csv
# Salidas: resultados/Víctimas por delito en colonia hipodromo.xlsx
# Paquetes: dplyr, lubridate, openxlsx, readr
# Nota: Usa el objeto Condesa una línea antes de crearlo: en una sesión limpia hay que omitir ese primer unique().
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

library(readr)
library(dplyr)
library(lubridate)
library(openxlsx)

# Depurar base de víctimas en CDMX 
VíctimasICAR <- read_csv("datos/victimasFGJ_acumulado_2024_05.csv", col_names = TRUE)
VíctimasICAR

# Revisar colonias únicas
unique(Condesa$colonia_catalogo)

# Filtrar primero un subset más pequeño 
Condesa <- VíctimasICAR %>% filter(alcaldia_hecho == "CUAUHTEMOC") %>% 
  filter(anio_hecho%in%c(2023,2024)) %>% filter(!competencia=="HECHO NO DELICTIVO")

# Conservar solo las colonias que inician con Hi - podromo
c <- subset(Condesa, grepl("^HI", Condesa$colonia_hecho, ignore.case = FALSE)) 

unique(c$colonia_hecho)

# Crear id único - consecutivo
n <- length(c$anio_inicio)
ID <- seq(1, n, 1)

# Imputar variable ID a base de datos
c$ID <- ID

# Reordenar la base
c <- c[,c(23,1:22)]

# Exportar base de delitos 1 a 1
write.xlsx(c, "resultados/Víctimas por delito en colonia hipodromo.xlsx")

# Crear tabla de 







