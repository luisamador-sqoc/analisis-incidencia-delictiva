# ======================================================================
# Compara los homicidios con arma de fuego en Iztapalapa (2018) reportados por el SESNSP y por la FGJ CDMX.
#
# Entradas: datos/Municipal-Delitos-2015-2020_jul2020.csv, datos/carpetas-de-investigacion-pgj-cdmx.csv
# Salidas: resultados/Homicidios_CDMX.csv
# Paquetes: dplyr, readr, stringr, tidyr
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

library(tidyr)
library(readr)
library(dplyr)
library(stringr)

### Cargar base del SESNSP
SESNSP <- read_csv("datos/Municipal-Delitos-2015-2020_jul2020.csv",
                        col_names = TRUE, locale = locale(encoding = "latin1")) %>% 
  gather(key= "Mes", value = "Denuncias", 10:21)

### Depurar base del SESNSP 
SESNSP.Hom <- SESNSP %>% 
  filter(Año %in% c(2016:2020) & Clave_Ent == 9 & `Subtipo de delito` == "Homicidio doloso" & 
           Modalidad == "Con arma de fuego")
SESNSP.Hom

### Cargar base de FGJCDMX
FGJCDMX <- read_csv("datos/carpetas-de-investigacion-pgj-cdmx.csv",
                    col_names = TRUE, locale = locale(encoding = "latin1"))
names(FGJCDMX)[1] = "Año_hechos"

### Depurar base de FGJCDMX 
FGJCDMX.Hom <- FGJCDMX %>% 
  filter(delito == "HOMICIDIO POR ARMA DE FUEGO") 
FGJCDMX.Hom
### No es necesario depurar fechas porque la base tiene carpetas desde 2016
min(FGJCDMX.Hom$ao_inicio)

### Base de SESNSP denuncias de Iztapalapa en 2018 por homicidio doloso con arma de fuego
SESNSP.Hom.Izt <- SESNSP.Hom %>% filter(Año == "2018" & Municipio == "Iztapalapa") %>% 
  select(-`Bien jurídico afectado`, -Clave_Ent, -Entidad, -`Cve. Municipio`, 
         -`Tipo de delito`, -Modalidad)
names(SESNSP.Hom.Izt)[5] = "Hom_SESNSP"
SESNSP.Hom.Izt

### Base de FGJCDMX denuncias de Iztapalapa en 2018 por homicidio doloso con arma de fuego
FGJCDMX.Hom.Izt <-  FGJCDMX.Hom %>% filter(ao_inicio == 2018 & str_detect(agencia, "^IZP")) %>% 
  group_by(mes_inicio) %>% count(delito)
names(FGJCDMX.Hom.Izt)[3] = "Hom_FGJCDMX"
names(FGJCDMX.Hom.Izt)[1] = "Mes"
FGJCDMX.Hom.Izt

### Unir bases de datos y hacer el comparativo de la diferencia
Hom.Izt <- left_join(SESNSP.Hom.Izt, FGJCDMX.Hom.Izt, by="Mes") %>% select(-delito) %>% 
  mutate(Diferencia = Hom_SESNSP-Hom_FGJCDMX)
Hom.Izt

### Escribir base de datos para trabajar en Tableau
write.csv(FGJCDMX.Hom, "resultados/Homicidios_CDMX.csv")
