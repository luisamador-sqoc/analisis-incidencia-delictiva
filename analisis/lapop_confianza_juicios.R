# ======================================================================
# Agrupa por sexo la pregunta de LAPOP 2019 sobre si las cortes garantizan un juicio justo.
#
# Entradas: datos/Mexico LAPOP AmericasBarometer 2019 v1.0_W.dta
# Salidas: en pantalla
# Paquetes: haven
# Nota: Usa %>% y group_by() sin cargar dplyr.
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

library(haven)

### Cargar base de datos de STATA
LAPOP2019 <- read_dta("datos/Mexico LAPOP AmericasBarometer 2019 v1.0_W.dta")
LAPOP2019

### Agrupar por sexo para -Cortes garantizan un juicio justo-
LAPOPsexo <- LAPOP2019 %>% group_by(q1, b1) %>% 
  summarise(Respuestas = sum(q1))
LAPOPsexo
