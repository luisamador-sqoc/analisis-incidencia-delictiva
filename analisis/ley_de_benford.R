# ======================================================================
# Contrasta el primer dígito de las denuncias municipales con la distribución de la ley de Benford.
#
# Entradas: datos/Municipal-Delitos-2015-2020_jul2020.csv
# Salidas: en pantalla
# Paquetes: dplyr, ggplot2, readr, stringr, tidyr
# Nota: Los totales de los porcentajes están escritos a mano para la base de julio de 2020.
# Ejecutar desde la carpeta principal del repositorio.
# ======================================================================

library(tidyr)
library(readr)
library(dplyr)
library(stringr)
library(ggplot2)

benford <- log10(1+1/(1:9)) # O log(1+1/(1:9), base = 10)
data.frame(benford)

LeyBenford <- read_csv("datos/Municipal-Delitos-2015-2020_jul2020.csv",
                   col_names = TRUE, locale = locale(encoding = "latin1")) %>% 
  gather(key= "Mes", value = "Denuncias", 10:21)

LeyBenford$Denuncias

class(LeyBenford$Denuncias)

LeyBenford <- LeyBenford %>% filter(!is.na (Denuncias))

LeyBenford <- LeyBenford %>% filter(!Denuncias == 0)

LeyBenford$Denuncias

Prop <- substr(LeyBenford$Denuncias, start = 1, stop = 1) 

Prop <- as.numeric(Prop)

Pruebaa <- LeyBenford %>% mutate(Inicial=Prop)

Pruebaa$Inicial

Pruebaa %>% filter(Inicial == 1) %>%  count(Inicial)
(679236/1280929)*100
#53.02683

Pruebaa %>% filter(Inicial == 2) %>%  count(Inicial)
(236313/1280929)*100
#18.44856

Pruebaa %>% filter(Inicial == 3) %>%  count(Inicial)
(121376/1280929)*100
#9.475623

Pruebaa %>% filter(Inicial == 4) %>%  count(Inicial)
(76346/1280929)*100
#5.960205

Pruebaa %>% filter(Inicial == 5) %>%  count(Inicial)
(53202/1280929)*100
#4.153392

Pruebaa %>% filter(Inicial == 6) %>%  count(Inicial)
(39920/1280929)*100
#3.116488

Pruebaa %>% filter(Inicial == 7) %>%  count(Inicial)
(30535/1280929)*100
#2.383817

Pruebaa %>% filter(Inicial == 8) %>%  count(Inicial)
(24058/1280929)*100
#1.878168

Pruebaa %>% filter(Inicial == 9) %>%  count(Inicial)
(19941/1280929)*100
#1.556761

ggplot(Pruebaa, aes(Inicial)) + geom_bar()




barplot(rev(Pruebaa$Inicial*100), # Revierte el orden
        las = 1, # Etiquetas del eje horizontales 
        main = "Ley de Benford",
        xlab = "%",
        ylab = "Dígitos",
        names.arg = c(9:1), # Dígitos orden inverso 
        horiz = TRUE,       # Barras horizontales
        col = "steelblue", 
        border = "white", 
        xlim = c(0, 35))    # Amplia el máximo de la escala




