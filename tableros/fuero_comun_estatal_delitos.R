# ======================================================================
# Prepara los delitos del fuero común por entidad, con población de CONAPO, para Tableau.
#
# Entradas: datos/Estatal-Delitos-2015-2025_jun2025.xlsx, datos/Pob_Inicio_1950_2070.xlsx
# Salidas: resultados/Delitos_Fuero_comun_Estatal_todos.xlsx
# Paquetes: dplyr, openxlsx, readr, readxl, tidyverse
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

library(tidyverse)
library(dplyr)
library(readxl)
library(readr)
library(openxlsx)

# Tablero de incidencia delictiva del fuero común Estatal

### Cargar base de delitos del fuero común
FCEstatal <- read_excel("datos/Estatal-Delitos-2015-2025_jun2025.xlsx")%>% 
  gather(key= "Mes", value = "Denuncias", 8:19)
FCEstatal

### Renombrar 
names(FCEstatal)[1] = "Year"
names(FCEstatal)[2] = "CLAVE_ENT"
names(FCEstatal)[4] = "Cuatro"

### Depurar columnas que no sirven para el ejercicio pronóstico
#FCEstatal <- FCEstatal %>% select (-Dos)
FCEstatal <- FCEstatal %>% select (-Cuatro)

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

# Conservar solo denuncias hasta junio 2025
FCEstatal <- FCEstatal %>% filter(Fecha < as.Date("2025-07-01"))

# Comprobación
#prueba2<- prueba %>% filter(Entidad=="Zacatecas") %>% filter(Modalidad=="Falsedad") %>% 
#  tail(200)

#Crear tasa
FCEstatal <- FCEstatal %>% 
  mutate(Tasa_anualizada=(Denuncias/PobTotal)*100000*12)

# Filtrar solo delitos más relevantes
sort(unique(Delitos.Estatal$`Subtipo de delito`))

FCEstatal <- FCEstatal %>% filter(`Subtipo de delito` %in% c("Abuso sexual", 
  "Acoso sexual", "Amenazas", "Corrupción de menores", 
  "Delitos cometidos por servidores públicos", "Extorsión", "Feminicidio",
  "Homicidio culposo", "Homicidio doloso", "Hostigamiento sexual", "Narcomenudeo",
  "Otros robos", "Robo a casa habitación", "Robo a institución bancaria",
  "Robo a negocio", "Robo a transeúnte en espacio abierto al público",
  "Robo a transeúnte en vía pública","Robo a transportista", "Robo de autopartes",
  "Robo de ganado", "Robo de maquinaria", "Robo de vehículo automotor",
  "Robo en transporte individual", "Robo en transporte público colectivo", 
  "Secuestro", "Trata de personas", "Violación equiparada", "Violencia familiar", 
  "Violencia de género en todas sus modalidades distinta a la violencia familiar",
  "Violación simple")) 

#Proporción de delitos de alto impacto
(length(FCEstatal$Fecha)/length(Delitos.Estatal$Year))*100 # 66.3%

# Guardar en excel ####
write.xlsx(FCEstatal, "resultados/Delitos_Fuero_comun_Estatal_todos.xlsx")

# Comprobación de limite de fechas en la base
Delitos.Estatal %>% filter(Year>=2024 & Mes == "Diciembre")

# Comprobación Sonora
FCEstatal %>% filter(Entidad=="Sonora") %>% 
  filter(`Tipo de delito`=="Violencia familiar") %>% 
  select(Fecha, Entidad, `Tipo de delito`, Denuncias, PobTotal) %>% 
  filter(str_detect(Fecha, "2023")) %>% summarise(sum(Denuncias))

FCEstatal %>% filter(Entidad=="Sonora") %>% 
  filter(`Tipo de delito`=="Violencia familiar") %>% 
  select(Fecha, Entidad, `Tipo de delito`, Denuncias, PobTotal) %>% 
  filter(str_detect(Fecha, "2023")) %>% summarise(min(PobTotal))

(8101/3066575)*100000
