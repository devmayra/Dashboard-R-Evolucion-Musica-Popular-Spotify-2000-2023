# ============================================================
#  ui.R — Análisis de Spotify (2000–2023)
#  Interfaz de usuario con shinydashboard
# ============================================================

ui <- dashboardPage(
  skin = "black",

  # ── HEADER ─────────────────────────────────────────────────
  dashboardHeader(
    title = tags$span(
      tags$img(src = "https://upload.wikimedia.org/wikipedia/commons/thumb/2/26/Spotify_logo_with_text.svg/559px-Spotify_logo_with_text.svg.png",
               height = "22px", style = "margin-right:8px; vertical-align:middle;"),
      tags$b("Análisis de Spotify (2000–2023)", style = "color:#1DB954; font-size:17px;")
    ),
    titleWidth = 320
  ),

  # ── SIDEBAR ────────────────────────────────────────────────
  dashboardSidebar(
    width = 260,
    tags$style(HTML("
      .main-sidebar { background-color: #191414 !important; }
      .sidebar-menu > li > a { color: #b3b3b3 !important; }
      .sidebar-menu > li.active > a,
      .sidebar-menu > li > a:hover { color: #1DB954 !important; border-left: 3px solid #1DB954; }
      .treeview-menu > li > a { color: #999 !important; }
    ")),
    sidebarMenu(
      id = "tabs",
      menuItem("Inicio",              tabName = "inicio",    icon = icon("music")),
      menuItem("Era 2000s — El Pop",  tabName = "era2000",   icon = icon("compact-disc")),
      menuItem("Era 2010s — El Giro", tabName = "era2010",   icon = icon("chart-line")),
      menuItem("Era 2020s — La Fusión",tabName = "era2020",  icon = icon("globe")),
      menuItem("Explorador",          tabName = "explorer",  icon = icon("search"))
    ),
    tags$hr(style = "border-color:#333; margin: 10px 15px;"),
    # ── Filtros globales ──
    tags$div(style = "padding: 0 15px;",
      tags$p(tags$b("Filtros globales", style = "color:#1DB954; font-size:13px;")),
      sliderInput("year_range", "Rango de años:",
                  min = 2000, max = 2023, value = c(2000, 2023), sep = "", step = 1),
      pickerInput("genre_filter", "Géneros:",
                  choices = c("Pop","Hip Hop / Rap","R&B / Soul","Rock / Alternativo",
                              "Latino","K-Pop / J-Pop","EDM / Electrónica","Country / Folk","Otros"),
                  selected = c("Pop","Hip Hop / Rap","R&B / Soul","Rock / Alternativo",
                               "Latino","K-Pop / J-Pop","EDM / Electrónica","Country / Folk","Otros"),
                  multiple = TRUE,
                  options = list(`actions-box` = TRUE, `title` = "Seleccioná géneros")),
      tags$hr(style = "border-color:#333;"),
      tags$p(tags$small("Fuente: Kaggle — Best Songs on Spotify 2000–2023",
                        style = "color:#666; font-size:11px;"))
    )
  ),

  # ── BODY ────────────────────────────────────────────────────
  dashboardBody(
    tags$head(
      tags$style(HTML("
        body, .content-wrapper, .main-footer { background-color: #121212 !important; }
        .box { background-color: #1e1e1e !important; border-top: 3px solid #1DB954; }
        .box-header { color: #ffffff !important; }
        .box-title { color: #1DB954 !important; font-weight: bold; }
        .info-box { background: #1e1e1e; }
        .info-box-text, .info-box-number { color: #ffffff !important; }
        h3.intro-title { color: #1DB954; font-size: 20px; margin-bottom: 6px; }
        p.intro-text  { color: #cccccc; font-size: 14px; line-height: 1.6; }
        .nav-tabs-custom { background: #1e1e1e; }
        .dataTables_wrapper { color: #ccc; }
        table.dataTable { background-color: #1e1e1e !important; color: #ccc !important; }
        table.dataTable thead th { background-color: #1DB954 !important; color: #000 !important; }
        table.dataTable tbody tr:hover { background-color: #2a2a2a !important; }
        .dataTables_filter input, .dataTables_length select {
          background-color: #2a2a2a; color: #ccc; border: 1px solid #444;
        }
      "))
    ),

    tabItems(

      # ── TAB: INICIO ──────────────────────────────────────────
      tabItem(tabName = "inicio",
        fluidRow(
          box(width = 12, title = NULL, solidHeader = FALSE,
            tags$div(style = "text-align:center; padding: 20px 0 10px;",
              tags$h2("🎵 ¿Puede la música revelar cómo se siente una generación?",
                      style = "color:#1DB954; font-size:26px;"),
              tags$p("Analizamos 2.385 canciones de los charts de Spotify entre 2000 y 2023.",
                     style = "color:#ccc; font-size:15px; margin-top:8px;"),
              tags$p("La energía, la alegría, el ritmo y los géneros cambiaron con el tiempo. ¿Accidente o reflejo de la sociedad?",
                     style = "color:#aaa; font-size:14px;")
            )
          )
        ),
        fluidRow(
          infoBoxOutput("box_total_canciones", width = 3),
          infoBoxOutput("box_total_generos",   width = 3),
          infoBoxOutput("box_anos_cubiertos",  width = 3),
          infoBoxOutput("box_artistas",        width = 3)
        ),
        fluidRow(
          box(width = 12, title = "Pulso emocional 2000–2023",
              tags$p(class = "intro-text",
                "Este gráfico muestra cómo evolucionó el promedio de tres características clave año a año:
                 energía (intensidad), bailabilidad y positividad emocional.
                 Usá los filtros del panel izquierdo para explorar períodos específicos."),
              plotlyOutput("line_overview", height = "380px"))
        )
      ),

      # ── TAB: ERA 2000s ───────────────────────────────────────
      tabItem(tabName = "era2000",
        fluidRow(
          box(width = 12, title = NULL,
            tags$h3(class = "intro-title", "Los 2000s: la era del pop masivo y la energía sin filtro"),
            tags$p(class = "intro-text",
              "La primera década del milenio estuvo dominada por el pop electrónico y el hip hop mainstream.
               La música era alta, bailable y optimista. Britney, Eminem, Beyoncé: todos apuntaban a la pista de baile.
               Explorá qué géneros reinaban y cómo sonaba esa época.")
          )
        ),
        fluidRow(
          box(width = 7, title = "Géneros dominantes por era",
              tags$p(class = "intro-text", "Participación porcentual de cada macro-género en los charts de cada década."),
              plotlyOutput("bar_generos_era", height = "350px")),
          box(width = 5, title = "BPM por era",
              tags$p(class = "intro-text", "Distribución del tempo (pulsos por minuto) en las tres eras. ¿Nos volvimos más lentos?"),
              selectInput("hist_era_sel", "Comparar era:",
                          choices = c("Todas las eras" = "all", "2000s", "2010s", "2020s"),
                          selected = "all"),
              plotlyOutput("hist_bpm", height = "310px"))
        )
      ),

      # ── TAB: ERA 2010s ───────────────────────────────────────
      tabItem(tabName = "era2010",
        fluidRow(
          box(width = 12, title = NULL,
            tags$h3(class = "intro-title", "Los 2010s: el giro emocional"),
            tags$p(class = "intro-text",
              "La segunda década trajo un cambio profundo: la valencia (positividad) cayó,
               el rap tomó el centro de la escena y la música se volvió más introspectiva.
               Drake, Adele, Kendrick Lamar: artistas que hablaban de dolor, identidad y contradicción.
               Los datos lo confirman.")
          )
        ),
        fluidRow(
          box(width = 12, title = "Evolución de las audio features por año",
              tags$p(class = "intro-text",
                "Seleccioná las variables que querés comparar. Notá cómo la valencia cae hacia 2015–2017
                 mientras la speechiness (presencia de palabras habladas) sube con el rap."),
              checkboxGroupButtons("features_sel",
                label = "Variables a mostrar:",
                choices = c("energy","danceability","valence","acousticness","speechiness"),
                selected = c("energy","valence","speechiness"),
                status = "success", size = "sm"),
              plotlyOutput("line_features", height = "380px"))
        ),
        fluidRow(
          box(width = 12, title = "Mapa de calor: correlación entre audio features",
              tags$p(class = "intro-text",
                "¿Qué variables se mueven juntas? Por ejemplo: ¿canciones más enérgicas son menos acústicas?
                 Filtrá por era para ver si las correlaciones cambian."),
              selectInput("heatmap_era", "Era para el heatmap:",
                          choices = c("Todas" = "all", "2000s", "2010s", "2020s"), selected = "all"),
              plotlyOutput("heatmap_corr", height = "380px"))
        )
      ),

      # ── TAB: ERA 2020s ───────────────────────────────────────
      tabItem(tabName = "era2020",
        fluidRow(
          box(width = 12, title = NULL,
            tags$h3(class = "intro-title", "Los 2020s: la fragmentación y la fusión global"),
            tags$p(class = "intro-text",
              "La pandemia, el streaming sin fronteras y las redes sociales produjeron un mercado musical
               hiperfragmentado: Bad Bunny, BTS y Olivia Rodrigo coexisten en los mismos charts.
               La música de los 2020s es emocionalmente ambigua y globalmente diversa. ¿Cómo se posicionan
               las canciones de hoy en términos de energía y positividad?")
          )
        ),
        fluidRow(
          box(width = 12, title = "Dispersión: Energía vs. Positividad emocional",
              tags$p(class = "intro-text",
                "Cada punto es una canción. El eje X muestra su energía, el eje Y su positividad (valence).
                 El color indica el género. Hacé hover para ver el título y el artista."),
              fluidRow(
                column(4, sliderInput("scatter_years", "Rango de años:",
                                      min = 2000, max = 2023, value = c(2020, 2023), sep = "", step = 1)),
                column(4, selectInput("scatter_color", "Colorear por:",
                                      choices = c("Género" = "macro_genre", "Era" = "era"), selected = "macro_genre")),
                column(4, sliderInput("scatter_pop", "Popularidad mínima:",
                                      min = 0, max = 100, value = 50, step = 5))
              ),
              plotlyOutput("scatter_energy_valence", height = "420px"))
        )
      ),

      # ── TAB: EXPLORADOR ──────────────────────────────────────
      tabItem(tabName = "explorer",
        fluidRow(
          box(width = 12, title = NULL,
            tags$h3(class = "intro-title", "Explorador de canciones"),
            tags$p(class = "intro-text",
              "Buscá cualquier canción, filtrá por género, año o popularidad.
               Podés descargar los resultados en CSV para tu propio análisis.")
          )
        ),
        fluidRow(
          box(width = 12, title = "Canciones — filtros interactivos",
              DTOutput("tabla_canciones"))
        )
      )
    ) # /tabItems
  ) # /dashboardBody
) # /dashboardPage
