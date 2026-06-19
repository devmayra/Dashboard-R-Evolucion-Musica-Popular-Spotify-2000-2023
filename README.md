# Dashboard R — Evolución de la Música Popular en Spotify (2000–2023)

Este proyecto explora cómo cambiaron los géneros musicales y las características de audio de las canciones más populares de Spotify entre los años 2000 y 2023.

A través de un dashboard interactivo desarrollado con R Shiny, se analizan variables como energía, positividad, bailabilidad, acústica, popularidad y tempo para identificar tendencias musicales y posibles cambios en el estado emocional reflejado por la música de cada época.


La aplicación permite explorar la evolución temporal de las principales métricas musicales, comparar décadas, visualizar cambios en los géneros dominantes y analizar canciones individuales mediante filtros interactivos.

## Estructura del proyecto

```
dashboard_spotify_R/
├── assets/
│   ├── preview1.png
│   └── preview2.png
├── data/
│   └── Best_Songs_on_Spotify_from_2000-2023.csv
├── global.R
├── server.R
├── ui.R
├── storytelling_analisis_spotify.pdf
└── README.md

```

> Para correr el dashboard se necesita el dataset en la carpeta `data/`

## Dependencias

```r
install.packages(c(
  "shiny", "shinydashboard", "ggplot2", "plotly",
  "dplyr", "tidyr", "DT", "shinyWidgets"
))
```

## Cómo correr la app

Desde la terminal, parado en la carpeta del proyecto:

```bash
Rscript -e "shiny::runApp()"
```

O desde la consola de R/RStudio/VS Code:

```r
shiny::runApp()
```

## Preview

![Dashboard preview 1](assets/preview1.png)

![Dashboard preview 2](assets/preview2.png)
