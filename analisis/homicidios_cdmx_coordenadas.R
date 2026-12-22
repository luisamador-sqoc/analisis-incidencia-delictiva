# ======================================================================
# Convierte las coordenadas UTM de homicidios en CDMX (2017-2019) a latitud y longitud.
#
# Entradas: datos/Homicidio 2017-2019 CDMX.csv
# Salidas: resultados/HomicidioCDMX.csv
# Paquetes: dplyr, ggplot2, proj4, readr
# Nota: Ejecuta install.packages("proj4") cada vez que corre. Usa la zona UTM 12 y luego suma 12 grados a la longitud: conviene revisar esa conversión, porque CDMX está en la zona 14.
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

### Cargar las librerias
library(readr)
library(dplyr)
library(ggplot2)

### Cargar la base de datos
HomCDMX <- read_csv("datos/Homicidio 2017-2019 CDMX.csv", col_names = TRUE)

### Limpiar la BBDD
BaseNueva <- HomCDMX %>% select(`FECHA DE INICIO AP`,`HORA DE INICIO AP`, `MODALIDAD - DELITO`, `FECHA HECHOS`,
                   `HORA HECHOS`, `ALCALDÍA HECHOS`, `COORD. X`, `COORD. Y`)

### Ajustar variables de fecha
BaseNueva$`FECHA DE INICIO AP` <- as.Date(BaseNueva$`FECHA DE INICIO AP`, format = "%d/%m/%y")
BaseNueva$`FECHA HECHOS` <- as.Date(BaseNueva$`FECHA HECHOS`, format = "%d/%m/%y")
BaseNueva

install.packages("proj4")
library(proj4)

### Clave de posicionamiento geográfico de México
proj4string <- "+proj=utm +zone=12 +ellps=GRS80 +towgs84=0,0,0,0,0,0,0 +units=m +no_defs" 

# Información por convertir
xy <- data.frame(x=BaseNueva$`COORD. X`, y=BaseNueva$`COORD. Y`)

# Transformación de la información
pj <- project(xy, proj4string, inverse=TRUE)
latlon <- data.frame(lat=pj$y, lon=pj$x)

# Restar 12 grados a la longitud
latlon$lon <- latlon$lon + 12

# Sustituir columnas en base
BaseNueva$`COORD. X` <- latlon$lat
BaseNueva$`COORD. Y` <- latlon$lon

BaseNueva

write.csv(BaseNueva,"resultados/HomicidioCDMX.csv")



