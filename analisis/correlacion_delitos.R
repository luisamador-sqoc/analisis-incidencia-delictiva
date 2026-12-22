# ======================================================================
# Calcula tasas por 100 mil habitantes de delitos estatales y federales y las une en una sola base para analizar correlaciones.
#
# Entradas: datos/Estatal-Delitos-2015-2024_dic2024.xlsx, datos/Incidencia del fuero federal 2012-2025_ene2025.xlsx, datos/Pob_Inicio_1950_2070.xlsx
# Salidas: resultados/Correlacion delitos.xlsx, resultados/DelitosPitch.csv
# Paquetes: dplyr, forecast, fpp2, ggplot2, openxlsx, readr, readxl, stringr, tidyr, tseries
# Nota: La variable Robos se arma con posiciones de columna: hay que revisarlas si cambia la base de origen.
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

### Cargar base de delitos del fuero común ####
FCEstatal <- read_excel("datos/Estatal-Delitos-2015-2024_dic2024.xlsx")%>% 
  gather(key= "Mes", value = "Denuncias", 8:19)
FCEstatal

### Renombrar 
names(FCEstatal)[1] = "Año"
names(FCEstatal)[4] = "Cuatro"

### Depurar columnas que no sirven para el ejercicio pronóstico
FCEstatal <- FCEstatal %>% select (-Cuatro)

# Conservar solo variables relevantes
FCEstatal <- FCEstatal %>% select(Año, Clave_Ent, Entidad, `Subtipo de delito`, Denuncias)

# Pasar a mayúsculas
FCEstatal$Entidad <- str_to_upper(FCEstatal$Entidad)

names(FCEstatal)[2] = "CLAVE"
names(FCEstatal)[3] = "ENTIDAD"
names(FCEstatal)[4] = "Subtipo"

FCEstatal

# Agrupar por subtipo penal todas las modalidades
FCEstatal <- FCEstatal %>% group_by(Año, CLAVE, ENTIDAD, Subtipo) %>%
  summarise(Denuncias = sum(Denuncias, na.rm = TRUE), .groups = "drop")
FCEstatal

# Comprobación
FCEstatal %>% filter(ENTIDAD=="AGUASCALIENTES") %>% filter(Año ==2015) %>% 
  filter(Subtipo=="Homicidio doloso")

# Agregando tasa por cada 100mil hab
### Cargar base de CONAPO: proyección de población por Estado de 1950 a 2070
PobEstatal <- read_excel("datos/Pob_Inicio_1950_2070.xlsx", col_names = TRUE)

### Renombrar Año para no afectar con los simbolos la base
names(PobEstatal)[2] = "Año"
names(PobEstatal)[4] = "CLAVE"

### Agrupar por municipio y año para cada observación
PobEstatal <- PobEstatal %>% group_by(CLAVE, Año) %>% 
  summarise(PobTotal = sum(POBLACION))

# Unión de bases
Delitos.Estatal <- left_join(FCEstatal, PobEstatal, by=c("CLAVE", "Año"))

#Crear tasa
Delitos.Estatal <- Delitos.Estatal %>% 
  mutate(Tasa=(Denuncias/PobTotal)*100000)
Delitos.Estatal

# Despivotear base de datos
Delitos.Estatal <- Delitos.Estatal %>% select(-PobTotal, -Denuncias) %>% 
  pivot_wider(
    names_from = Subtipo, 
    values_from = Tasa, 
    values_fn = sum,  # Sumar los valores duplicados
    values_fill = 0   # Rellenar con 0 si hay valores faltantes
  )
Delitos.Estatal

# Fuero federal a nivel estatal####

### Cargar base de delitos del fuero común
Ffederal <- read_excel("datos/Incidencia del fuero federal 2012-2025_ene2025.xlsx")%>% 
  gather(key= "Mes", value = "Denuncias", 7:18)
Ffederal

### Renombrar 
names(Ffederal)[1] = "Año"
names(Ffederal)[2] = "CLAVE"

# Quitar los años antes de 2015
Ffederal <- Ffederal %>% filter(!Año<2015)

# Conservar solo variables relevantes
Ffederal <- Ffederal %>% select(Año, CLAVE, ENTIDAD, TIPO, Denuncias)
Ffederal

# Agrupar para tener todo el año junto (está por meses)
Ffederal <- Ffederal %>% group_by(Año, CLAVE, ENTIDAD, TIPO) %>%
  summarise(Denuncias = sum(Denuncias, na.rm = TRUE), .groups = "drop")
Ffederal

# Comprobación
Ffederal %>% filter(ENTIDAD=="AGUASCALIENTES") %>% filter(Año ==2015) %>% 
  filter(TIPO=="TRAFICO")

# Unión de bases
Delitos.Federal <- left_join(Ffederal, PobEstatal, by=c("CLAVE", "Año"))

#Crear tasa
Delitos.Federal <- Delitos.Federal %>% 
  mutate(Tasa=(Denuncias/PobTotal)*100000)
Delitos.Federal

# Despivotear base de datos
#Ffederal<- pivot_wider(Ffederal, names_from = TIPO, values_from = Denuncias)

Delitos.Federal <- Delitos.Federal %>% select(-Denuncias, -PobTotal) %>% 
  pivot_wider(
    names_from = TIPO, 
    values_from = Tasa, 
    values_fn = list(Denuncias = sum),  # Asegurar que se sume
    values_fill = list(Denuncias = 0)   # Llenar valores faltantes con 0
  )
# Quitando observaciones de enero 2025
Delitos.Federal <- Delitos.Federal %>% filter(!Año==2025)

# Depurar delitos antes de unión ####
colnames(Delitos.Federal)
Federal <- Delitos.Federal %>% select(Año, CLAVE, ENTIDAD,
  TRAFICO, `CONTRA LA SALUD EN SU MODALIDAD DE NARCOMENUDEO`,`CONTRA LA SALUD`,
  `LEY FEDERAL PARA PREVENIR Y SANCIONAR LOS DELITOS COMETIDOS EN MATERIA DE HIDROCARBUROS (L.F.P.S.D.C.M.H.)`,
  `LEY FEDERAL DE ARMAS DE FUEGO Y EXPLOSIVOS (L.F.A.F.E.)`)
Federal

colnames(Delitos.Estatal)
# Crear variable de robos
Delitos.Estatal <- Delitos.Estatal %>% mutate(Robos = rowSums(across(c(36,38:50)), na.rm = TRUE))

Estatal <- Delitos.Estatal %>% select(Año, CLAVE, ENTIDAD, Extorsión, `Homicidio doloso`, 
                              `Violencia familiar`,Robos, Amenazas)

Todos <- full_join(Federal, Estatal, by=c("Año","CLAVE"))

names(Todos)[7] = "ROBO_HIDROCARBUROS"
names(Todos)[9] = "ENTIDAD"
names(Todos)[5] = "CONTRA_SALUD_NARCOMENUDEO"
names(Todos)[6] = "CONTRA_SALUD"
names(Todos)[8] = "ARMAS_FUEGO"

colnames(Todos)

Todos <- Todos %>% select(-ENTIDAD.x)
Todos

# Guardar en excel ####
write.csv(Todos, "resultados/DelitosPitch.csv")

write.xlsx(Todos, "resultados/Correlacion delitos.xlsx")

