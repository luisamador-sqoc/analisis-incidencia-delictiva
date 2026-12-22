# Análisis de incidencia delictiva en México

Scripts en R (y un notebook en Python) para limpiar, unir y explorar datos públicos de incidencia delictiva: SESNSP, FGJ CDMX y CONAPO. Varios preparan las bases que alimentan tableros de Tableau.

## Qué vas a encontrar

En México, los datos abiertos de incidencia delictiva vienen de varias instituciones, en formatos distintos y con los meses repartidos en columnas. Este repositorio reúne scripts que resuelven ese trabajo previo y algunos análisis hechos con esas bases.

- **Preparar bases para tableros** (`tableros/`): pasar los meses de columnas a filas, armar fechas, unir la población de CONAPO y exportar un archivo listo para Tableau.
- **Responder preguntas concretas** (`analisis/`): ¿coinciden las cifras del SESNSP con las de la fiscalía local?, ¿siguen las denuncias la ley de Benford?, ¿cómo se comparan los delitos estatales y federales por cada 100 mil habitantes?

## Para quién es

Para estudiantes, periodistas, analistas y organizaciones que trabajan con datos de seguridad en México y buscan un punto de partida. Ayuda conocer lo básico de R y `dplyr`.

## Por dónde empezar

1. [fuero_comun_estatal_delitos.R](tableros/fuero_comun_estatal_delitos.R): el flujo completo, de la base oficial a un archivo para Tableau.
2. [correlacion_delitos.R](analisis/correlacion_delitos.R): cómo calcular tasas y unir fuero común y federal.
3. [ley_de_benford.R](analisis/ley_de_benford.R): un ejercicio corto para explorar la calidad de los datos.

## Fuentes de datos

| Fuente | Qué aporta |
|---|---|
| [SESNSP](https://www.gob.mx/sesnsp) | Delitos y víctimas del fuero común, e incidencia del fuero federal |
| [Datos abiertos de la CDMX](https://datos.cdmx.gob.mx) | Carpetas de investigación y víctimas de la FGJ CDMX |
| [CONAPO](https://www.gob.mx/conapo) | Proyecciones de población para calcular tasas |
| [LAPOP](https://www.vanderbilt.edu/lapop/) | Encuesta sobre confianza en las instituciones |

Las bases no están incluidas: descárgalas de su fuente. Los delitos denunciados no son todos los delitos que ocurren, así que conviene interpretar los resultados con esa cautela.

## Contenido

### `tableros/`

| Archivo | Qué hace |
|---|---|
| [fuero_comun_estatal_delitos.R](tableros/fuero_comun_estatal_delitos.R) | Prepara los delitos del fuero común por entidad, con población de CONAPO, para Tableau. |
| [fuero_comun_estatal_victimas.R](tableros/fuero_comun_estatal_victimas.R) | Prepara las víctimas del fuero común por entidad, con población de CONAPO, para Tableau. |
| [cdmx_victimas.R](tableros/cdmx_victimas.R) | Agrega un identificador consecutivo a la base de víctimas de la FGJ CDMX y la exporta. |
| [cdmx_carpetas_investigacion.R](tableros/cdmx_carpetas_investigacion.R) | Depura las carpetas de investigación de la FGJ CDMX, filtra 2024 y asigna la clave de municipio a cada alcaldía. |
| [fuero_federal_estatal.R](tableros/fuero_federal_estatal.R) | Pasa la incidencia del fuero federal a formato largo por mes y le une la población por entidad. |

### `analisis/`

| Archivo | Qué hace |
|---|---|
| [correlacion_delitos.R](analisis/correlacion_delitos.R) | Calcula tasas por 100 mil habitantes de delitos estatales y federales y las une en una sola base para analizar correlaciones. |
| [cdmx_victimas_por_colonia.R](analisis/cdmx_victimas_por_colonia.R) | Filtra víctimas de la alcaldía Cuauhtémoc en colonias que inician con "HI" (Hipódromo), 2023 y 2024. |
| [homicidio_iztapalapa_sesnsp_vs_fgj.R](analisis/homicidio_iztapalapa_sesnsp_vs_fgj.R) | Compara los homicidios con arma de fuego en Iztapalapa (2018) reportados por el SESNSP y por la FGJ CDMX. |
| [homicidios_cdmx_coordenadas.R](analisis/homicidios_cdmx_coordenadas.R) | Convierte las coordenadas UTM de homicidios en CDMX (2017-2019) a latitud y longitud. |
| [ley_de_benford.R](analisis/ley_de_benford.R) | Contrasta el primer dígito de las denuncias municipales con la distribución de la ley de Benford. |
| [lapop_confianza_juicios.R](analisis/lapop_confianza_juicios.R) | Agrupa por sexo la pregunta de LAPOP 2019 sobre si las cortes garantizan un juicio justo. |
| [homicidios_iztapalapa.ipynb](analisis/homicidios_iztapalapa.ipynb) | Notebook que explora homicidios con arma de fuego en Iztapalapa con datos del SESNSP y la FGJ CDMX. |

## Cómo usarlo

1. Coloca los archivos de entrada en `datos/`; la lista está en [datos/README.md](datos/README.md).
2. Ejecuta los scripts desde la carpeta principal del repositorio. Lo que generan se guarda en `resultados/`.
3. Para R, instala los paquetes:

```r
install.packages(c("dplyr", "forecast", "fpp2", "ggplot2", "haven", "lubridate", "openxlsx", "proj4", "readr", "readxl", "sf", "stringr", "tidyr", "tidyverse", "tseries"))
```

Para Python:

```
pip install -r requirements.txt
```

`datos/` y `resultados/` están excluidos de Git: las bases no se suben.

## Notas

- `analisis/correlacion_delitos.R`: La variable Robos se arma con posiciones de columna: hay que revisarlas si cambia la base de origen.
- `analisis/cdmx_victimas_por_colonia.R`: Usa el objeto Condesa una línea antes de crearlo: en una sesión limpia hay que omitir ese primer unique().
- `analisis/homicidios_cdmx_coordenadas.R`: Ejecuta install.packages("proj4") cada vez que corre. Usa la zona UTM 12 y luego suma 12 grados a la longitud: conviene revisar esa conversión, porque CDMX está en la zona 14.
- `analisis/ley_de_benford.R`: Los totales de los porcentajes están escritos a mano para la base de julio de 2020.
- `analisis/lapop_confianza_juicios.R`: Usa %>% y group_by() sin cargar dplyr.
- `analisis/homicidios_iztapalapa.ipynb`: Se guarda sin resultados de celdas.

## Licencia

[MIT](LICENSE): puedes usar, adaptar y compartir este código, siempre que conserves el aviso de autoría. Los datos de terceros siguen las condiciones de su fuente.
