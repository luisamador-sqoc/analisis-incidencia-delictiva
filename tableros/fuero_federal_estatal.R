# ======================================================================
# Pasa la incidencia del fuero federal a formato largo por mes y le une la población por entidad.
#
# Entradas: datos/Incidencia del fuero federal 2012-2024_jun2024.xlsx, datos/base_municipios_final_datos_01.csv, datos/base_municipios_final_datos_02.csv
# Salidas: resultados/Delitos_Fuero_Federal_Estatal.xlsx
# Paquetes: dplyr, forecast, fpp2, ggplot2, openxlsx, readr, readxl, stringr, tidyr, tseries
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

library(tidyr)
library(readr)
library(dplyr)
library(stringr)
library(fpp2)
library(ggplot2)
library(forecast)
library(tseries)
library(readxl)
library(openxlsx)

# Fuero federal a nivel estatal####

### Cargar base de delitos del fuero común
Ffederal <- read_excel("datos/Incidencia del fuero federal 2012-2024_jun2024.xlsx")%>% 
  gather(key= "Mes", value = "Denuncias", 7:18)
Ffederal

#FCEstatal1 <- read_csv("datos/Estatal-Delitos-2015-2020_oct2020.csv",
#                     col_names = TRUE) %>% 
#gather(key= "Mes", value = "Denuncias", 8:19)
#FCEstatal1

### Renombrar 
names(Ffederal)[1] = "Year"
names(Ffederal)[2] = "CLAVE_ENT"

# Quitar los años antes de 2015
#Ffederal <- Ffederal %>% filter(!Year<2015)

### Cargar base de CONAPO población por municipio de 2015 a 2030
CONAPO_PobT1 <- read_csv("datos/base_municipios_final_datos_01.csv",
                         col_names = TRUE, locale = locale(encoding = "latin1"))
CONAPO_PobT2 <- read_csv("datos/base_municipios_final_datos_02.csv",
                         col_names = TRUE, locale = locale(encoding = "latin1"))

### Unir bases de datos
PobMunicipal <- full_join(CONAPO_PobT1, CONAPO_PobT2)

### Renombrar Año para no afectar con los simbolos la base
names(PobMunicipal)[7] = "Year"

### Agrupar por municipio y año para cada observación
PobEstatal <- PobMunicipal %>% group_by(CLAVE_ENT, Year) %>% 
  summarise(PobTotal = sum(POB))

Delitos.Estatal <- left_join(Ffederal, PobEstatal, by=c("CLAVE_ENT", "Year"))

Ffederal <- Delitos.Estatal

# Chiapas
#Chiapas2 <- Delitos.Estatal %>% group_by(Mes, Year, `Tipo de delito`, `Subtipo de delito`, Modalidad) %>% 
#  summarise(Denuncias1 = sum(Denuncias), PobNacional=sum(PobTotal))

#FCEstatal <- Chiapas2

### Cambiar mes
Ffederal$Mes <- ifelse(Ffederal$Mes == "ENERO", 01,
                        ifelse(Ffederal$Mes == "FEBRERO", 02,
                               ifelse(Ffederal$Mes == "MARZO", 03, 
                                      ifelse(Ffederal$Mes == "ABRIL", 04,
                                             ifelse(Ffederal$Mes == "MAYO", 05, 
                                                    ifelse(Ffederal$Mes == "JUNIO", 06,
                                                           ifelse(Ffederal$Mes == "JULIO", 07, 
                                                                  ifelse(Ffederal$Mes == "AGOSTO", 08,
                                                                         ifelse(Ffederal$Mes == "SEPTIEMBRE", 09,
                                                                                ifelse(Ffederal$Mes == "OCTUBRE", 10, 
                                                                                       ifelse(Ffederal$Mes == "NOVIEMBRE", 11, 
                                                                                              ifelse(Ffederal$Mes == "DICIEMBRE", 12, 
                                                                                                     NA))))))))))))

### Crear columna de fecha
Ffederal$Day <- "01"
Ffederal <- unite(Ffederal, Fecha, c(7,10,1), sep = "-")

### Convertir a formato de fecha
Ffederal$Fecha <- as.Date(Ffederal$Fecha, format="%m-%d-%Y")
Ffederal

# Guardar en excel ####
write.xlsx(Ffederal, "resultados/Delitos_Fuero_Federal_Estatal.xlsx")


