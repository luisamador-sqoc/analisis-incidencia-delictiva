# ======================================================================
# Prepara las víctimas del fuero común por entidad, con población de CONAPO, para Tableau.
#
# Entradas: datos/Estatal-Víctimas-2015-2024_abr2024.xlsx, datos/Pob_Inicio_1950_2070.xlsx
# Salidas: resultados/Victimas_Nacional.csv
# Paquetes: dplyr, openxlsx, readr, readxl, tidyverse
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

library(tidyverse)
library(dplyr)
library(readxl)
library(readr)
library(openxlsx)

# Tablero de incidencia delictiva del fuero común Estatal - Víctimas

### Cargar base de delitos del fuero común
FCEstatal <- read_excel("datos/Estatal-Víctimas-2015-2024_abr2024.xlsx") %>% 
  gather(key= "Mes", value = "Denuncias", 10:21)
FCEstatal

### Renombrar 
names(FCEstatal)[1] = "Year"
names(FCEstatal)[2] = "CLAVE_ENT"
names(FCEstatal)[4] = "Cuatro"

### Depurar columnas que no sirven para el ejercicio pronóstico
#FCEstatal <- FCEstatal %>% select (-Dos)
FCEstatal <- FCEstatal %>% select (-Cuatro)

FCEstatal <- FCEstatal %>% group_by(Year, CLAVE_ENT, Entidad, `Tipo de delito`, 
                                    `Subtipo de delito`, Modalidad,Mes) %>% 
  summarise(Denuncias = sum(Denuncias))

### Cargar base de CONAPO: proyección de población por Estado de 1950 a 2070
PobEstatal <- read_excel("datos/Pob_Inicio_1950_2070.xlsx", col_names = TRUE)

### Renombrar Año para no afectar con los simbolos la base
names(PobEstatal)[2] = "Year"
names(PobEstatal)[4] = "CLAVE_ENT"

### Agrupar por municipio y año para cada observación
PobEstatal <- PobEstatal %>% group_by(CLAVE_ENT, Year) %>% 
  summarise(PobTotal = sum(POBLACION))

Delitos.Estatal <- left_join(FCEstatal, PobEstatal, by=c("CLAVE_ENT", "Year"))

FCEstatal <- Delitos.Estatal

### Cambiar mes
FCEstatal$Mes <- ifelse(FCEstatal$Mes == "Enero", 01,
                        ifelse(FCEstatal$Mes == "Febrero", 02,
                               ifelse(FCEstatal$Mes == "Marzo", 03, 
                                      ifelse(FCEstatal$Mes == "Abril", 04,
                                             ifelse(FCEstatal$Mes == "Mayo", 05, 
                                                    ifelse(FCEstatal$Mes == "Junio", 06,
                                                           ifelse(FCEstatal$Mes == "Julio", 07, 
                                                                  ifelse(FCEstatal$Mes == "Agosto", 08,
                                                                         ifelse(FCEstatal$Mes == "Septiembre", 09,
                                                                                ifelse(FCEstatal$Mes == "Octubre", 10, 
                                                                                       ifelse(FCEstatal$Mes == "Noviembre", 11, 
                                                                                              ifelse(FCEstatal$Mes == "Diciembre", 12, 
                                                                                                     NA))))))))))))

### Crear columna de fecha
FCEstatal <- FCEstatal %>% mutate(Day="01")
FCEstatal <- unite(FCEstatal, Fecha, c(7,10,1), sep = "-")

### Convertir a formato de fecha
FCEstatal$Fecha <- as.Date(FCEstatal$Fecha, format="%m-%d-%Y")
FCEstatal

#Crear tasa
FCEstatal <- FCEstatal %>% 
  mutate(Tasa_anualizada=(Denuncias/PobTotal)*100000)

write.csv(FCEstatal, "resultados/Victimas_Nacional.csv")



