# ======================================================================
# Depura las carpetas de investigación de la FGJ CDMX, filtra 2024 y asigna la clave de municipio a cada alcaldía.
#
# Entradas: datos/carpetasFGJ_acumulado_2024_09.csv
# Salidas: resultados/Denuncias CDMX primer semestre 2024.xlsx
# Paquetes: dplyr, lubridate, openxlsx, readr, sf
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

library(readr)
library(dplyr)
library(lubridate)
library(openxlsx)

# Depurar base de carpetas en CDMX 
DenunciasCDMX <- read_csv("datos/carpetasFGJ_acumulado_2024_09.csv", col_names = TRUE)
DenunciasCDMX

DenunciasCDMX <- DenunciasCDMX %>% filter(!categoria_delito %in%c("DELITO DE BAJO IMPACTO", 
                                                 "HECHO NO DELICTIVO"))

# Crear id único - consecutivo
n <- length(DenunciasCDMX$anio_inicio)
ID <- seq(1, n, 1)

# Imputar variable ID a base de datos
DenunciasCDMX$ID <- ID

#write.xlsx(DenunciasCDMX, "resultados/DenunciasCDMX.xlsx")

# Conservar solo primer semestre de 2024
Denuncias2024 <- DenunciasCDMX %>% filter(anio_hecho == 2024) %>% filter(!mes_hecho=="Julio")
# comprobación
unique(Denuncias2024$mes_hecho)



# Imputar entidad federativa
Denuncias2024$Cve_Ent <- "09"

# Reordenar la base
Denuncias2024 <- Denuncias2024[,c(22,1:21,23)]

# Creando columna para asociar clave del municipio a cada Alcaldía de CDMX
unique(Denuncias2024$alcaldia_catalogo)
Denuncias2024$CVE_MUN <- ifelse(Denuncias2024$alcaldia_catalogo == "Tlalpan", "012",
                                ifelse(Denuncias2024$alcaldia_catalogo == "La Magdalena Contreras", "008",
                                       ifelse(Denuncias2024$alcaldia_catalogo == "Benito Juárez", "014",
                                              ifelse(Denuncias2024$alcaldia_catalogo == "Venustiano Carranza", "017",
                                                     ifelse(Denuncias2024$alcaldia_catalogo == "Iztapalapa", "007",
                                                            ifelse(Denuncias2024$alcaldia_catalogo == "Cuauhtémoc", "015",
                                                                   ifelse(Denuncias2024$alcaldia_catalogo == "Coyoacán", "003",
                                                                          ifelse(Denuncias2024$alcaldia_catalogo == "Xochimilco", "013",
                                                                                 ifelse(Denuncias2024$alcaldia_catalogo == "Azcapotzalco", "002",
                                                                                        ifelse(Denuncias2024$alcaldia_catalogo == "Iztacalco", "006",
                                                                                               ifelse(Denuncias2024$alcaldia_catalogo == "Gustavo A. Madero", "005",
                                                                                                      ifelse(Denuncias2024$alcaldia_catalogo == "Tláhuac", "011",
                                                                                                             ifelse(Denuncias2024$alcaldia_catalogo == "Miguel Hidalgo", "016",
                                                                                                                    ifelse(Denuncias2024$alcaldia_catalogo == "Milpa Alta", "009",
                                                                                                                           ifelse(Denuncias2024$alcaldia_catalogo == "Álvaro Obregón", "010",
                                                                                                                                  ifelse(Denuncias2024$alcaldia_catalogo == "Cuajimalpa de Morelos", "004",
                                                                                                                                         NA))))))))))))))))

unique(Denuncias2024$CVE_MUN)

# Exportar base de denuncias CDMX primer semestre de 2024
write.xlsx(Denuncias2024, "resultados/Denuncias CDMX primer semestre 2024.xlsx")

# Editando shape para conservar solo poligonos de CDMX
library(sf)

# Cargar el shapefile
ShapeMex <- st_read("Mi Repositorio de Tableau/Tableros/conjunto_de_datos/00mun.shp")

# Ver los primeros registros del shapefile
head(ShapeMex)

# Guardar extracto solo con los poligonos de CDMX
ShapeCDMX <- ShapeMex %>% filter(CVE_ENT == "09")

# Exportar Shapefile
st_write(ShapeCDMX, "Mi Repositorio de Tableau/Tableros/conjunto_de_datos/00munCDMX.shp")




