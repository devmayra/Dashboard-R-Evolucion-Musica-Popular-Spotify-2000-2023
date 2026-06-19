# ============================================================
#  server.R — Análisis de Spotify (2000–2023)
#  Lógica del servidor: reactivos, gráficos y tabla
# ============================================================

server <- function(input, output, session) {

  # ── DATOS REACTIVOS (responden a filtros globales) ──────────
  df_filtrado <- reactive({
    df %>%
      filter(
        year >= input$year_range[1],
        year <= input$year_range[2],
        macro_genre %in% input$genre_filter
      )
  })

  df_year_filtrado <- reactive({
    df_filtrado() %>%
      group_by(year) %>%
      summarise(
        energy       = mean(energy, na.rm = TRUE),
        danceability = mean(danceability, na.rm = TRUE),
        valence      = mean(valence, na.rm = TRUE),
        acousticness = mean(acousticness, na.rm = TRUE),
        speechiness  = mean(speechiness, na.rm = TRUE),
        bpm          = mean(bpm, na.rm = TRUE),
        .groups = "drop"
      )
  })

  # ── INFO BOXES ───────────────────────────────────────────────
  output$box_total_canciones <- renderInfoBox({
    infoBox("Canciones", nrow(df_filtrado()), icon = icon("music"),
            color = "green", fill = TRUE)
  })

  output$box_total_generos <- renderInfoBox({
    n <- df_filtrado() %>% pull(macro_genre) %>% n_distinct()
    infoBox("Géneros", n, icon = icon("tags"), color = "olive", fill = TRUE)
  })

  output$box_anos_cubiertos <- renderInfoBox({
    r <- range(df_filtrado()$year, na.rm = TRUE)
    infoBox("Período", paste0(r[1], " – ", r[2]), icon = icon("calendar"),
            color = "teal", fill = TRUE)
  })

  output$box_artistas <- renderInfoBox({
    n <- df_filtrado() %>% pull(artist) %>% n_distinct()
    infoBox("Artistas", n, icon = icon("user"), color = "light-blue", fill = TRUE)
  })

  # ── VIZ 1: LÍNEA OVERVIEW (Inicio) ───────────────────────────
  output$line_overview <- renderPlotly({
    d <- df_year_filtrado() %>%
      select(year, energy, danceability, valence) %>%
      rename("Energía" = energy, "Bailabilidad" = danceability, "Positividad" = valence) %>%
      pivot_longer(-year, names_to = "feature", values_to = "valor")

    colores <- c("Energía" = "#1DB954", "Bailabilidad" = "#3498DB", "Positividad" = "#E74C3C")

    p <- ggplot(d, aes(x = year, y = valor, color = feature, group = feature)) +
      geom_line(linewidth = 1.2) +
      geom_point(size = 2, alpha = 0.8) +
      scale_color_manual(values = colores) +
      scale_x_continuous(breaks = seq(2000, 2023, 2)) +
      scale_y_continuous(limits = c(0, 100)) +
      labs(x = NULL, y = "Promedio (0–100)", color = NULL) +
      theme_minimal(base_size = 12) +
      theme(
        plot.background  = element_rect(fill = "#1e1e1e", color = NA),
        panel.background = element_rect(fill = "#1e1e1e", color = NA),
        panel.grid.major = element_line(color = "#2e2e2e"),
        panel.grid.minor = element_blank(),
        axis.text  = element_text(color = "#cccccc"),
        axis.title = element_text(color = "#cccccc"),
        legend.background = element_rect(fill = "#1e1e1e"),
        legend.text = element_text(color = "#cccccc")
      )
    ggplotly(p, tooltip = c("x", "y", "color")) %>%
      layout(legend = list(font = list(color = "#ccc")),
             paper_bgcolor = "#1e1e1e", plot_bgcolor = "#1e1e1e")
  })

  # ── VIZ 2: BARRAS APILADAS — géneros por era ─────────────────
  output$bar_generos_era <- renderPlotly({
    d <- df_filtrado() %>%
      group_by(era, macro_genre) %>%
      summarise(n = n(), .groups = "drop") %>%
      group_by(era) %>%
      mutate(pct = round(n / sum(n) * 100, 1)) %>%
      ungroup()

    p <- ggplot(d, aes(x = era, y = pct, fill = macro_genre,
                        text = paste0(macro_genre, ": ", pct, "%"))) +
      geom_bar(stat = "identity", position = "stack") +
      scale_fill_manual(values = genre_colors) +
      labs(x = NULL, y = "Participación (%)", fill = NULL) +
      theme_minimal(base_size = 12) +
      theme(
        plot.background  = element_rect(fill = "#1e1e1e", color = NA),
        panel.background = element_rect(fill = "#1e1e1e", color = NA),
        panel.grid.major = element_line(color = "#2e2e2e"),
        panel.grid.minor = element_blank(),
        axis.text  = element_text(color = "#cccccc"),
        axis.title = element_text(color = "#cccccc"),
        legend.background = element_rect(fill = "#1e1e1e"),
        legend.text = element_text(color = "#cccccc")
      )
    ggplotly(p, tooltip = "text") %>%
      layout(paper_bgcolor = "#1e1e1e", plot_bgcolor = "#1e1e1e",
             legend = list(font = list(color = "#ccc")))
  })

  # ── VIZ 3: HISTOGRAMA BPM por era ────────────────────────────
  output$hist_bpm <- renderPlotly({
    d <- if (input$hist_era_sel == "all") df_filtrado() else df_filtrado() %>% filter(era == input$hist_era_sel)

    p <- ggplot(d, aes(x = bpm, fill = era)) +
      geom_histogram(binwidth = 5, alpha = 0.8, color = "#1e1e1e") +
      scale_fill_manual(values = c("2000s" = "#1DB954", "2010s" = "#3498DB", "2020s" = "#E74C3C")) +
      labs(x = "BPM", y = "Cantidad de canciones", fill = "Era") +
      theme_minimal(base_size = 12) +
      theme(
        plot.background  = element_rect(fill = "#1e1e1e", color = NA),
        panel.background = element_rect(fill = "#1e1e1e", color = NA),
        panel.grid.major = element_line(color = "#2e2e2e"),
        panel.grid.minor = element_blank(),
        axis.text  = element_text(color = "#cccccc"),
        axis.title = element_text(color = "#cccccc"),
        legend.background = element_rect(fill = "#1e1e1e"),
        legend.text = element_text(color = "#cccccc")
      )
    ggplotly(p) %>%
      layout(paper_bgcolor = "#1e1e1e", plot_bgcolor = "#1e1e1e",
             legend = list(font = list(color = "#ccc")))
  })

  # ── VIZ 4: LÍNEA multi-feature (2010s) ───────────────────────
  output$line_features <- renderPlotly({
    req(input$features_sel)

    d <- df_year_filtrado() %>%
      select(year, all_of(input$features_sel)) %>%
      pivot_longer(-year, names_to = "feature", values_to = "valor")

    feat_labels <- c(energy = "Energía", danceability = "Bailabilidad", valence = "Positividad",
                     acousticness = "Acústica", speechiness = "Rap/Palabra")
    feat_colors <- c(energy = "#1DB954", danceability = "#3498DB", valence = "#E74C3C",
                     acousticness = "#F39C12", speechiness = "#9B59B6")

    p <- ggplot(d, aes(x = year, y = valor, color = feature, group = feature)) +
      geom_line(linewidth = 1.2) +
      geom_point(size = 2) +
      scale_color_manual(values = feat_colors[input$features_sel],
                         labels = feat_labels[input$features_sel]) +
      scale_x_continuous(breaks = seq(2000, 2023, 2)) +
      labs(x = NULL, y = "Promedio (0–100)", color = NULL) +
      theme_minimal(base_size = 12) +
      theme(
        plot.background  = element_rect(fill = "#1e1e1e", color = NA),
        panel.background = element_rect(fill = "#1e1e1e", color = NA),
        panel.grid.major = element_line(color = "#2e2e2e"),
        panel.grid.minor = element_blank(),
        axis.text  = element_text(color = "#cccccc"),
        axis.title = element_text(color = "#cccccc"),
        legend.background = element_rect(fill = "#1e1e1e"),
        legend.text = element_text(color = "#cccccc")
      )
    ggplotly(p, tooltip = c("x", "y", "color")) %>%
      layout(paper_bgcolor = "#1e1e1e", plot_bgcolor = "#1e1e1e",
             legend = list(font = list(color = "#ccc")))
  })

  # ── VIZ 5: HEATMAP correlaciones ─────────────────────────────
  output$heatmap_corr <- renderPlotly({
    d <- if (input$heatmap_era == "all") df_filtrado() else df_filtrado() %>% filter(era == input$heatmap_era)

    vars <- c("energy", "danceability", "valence", "acousticness", "speechiness", "bpm", "popularity")
    mat  <- cor(d[, vars], use = "complete.obs")
    mat_long <- as.data.frame(as.table(mat)) %>%
      rename(x = Var1, y = Var2, corr = Freq) %>%
      mutate(corr = round(corr, 2))

    p <- ggplot(mat_long, aes(x = x, y = y, fill = corr,
                               text = paste0(x, " × ", y, ": ", corr))) +
      geom_tile(color = "#1e1e1e") +
      geom_text(aes(label = corr), size = 3, color = "white") +
      scale_fill_gradient2(low = "#E74C3C", mid = "#2e2e2e", high = "#1DB954",
                           midpoint = 0, limits = c(-1, 1)) +
      labs(x = NULL, y = NULL, fill = "r") +
      theme_minimal(base_size = 11) +
      theme(
        plot.background  = element_rect(fill = "#1e1e1e", color = NA),
        panel.background = element_rect(fill = "#1e1e1e", color = NA),
        axis.text  = element_text(color = "#cccccc", size = 10),
        axis.text.x = element_text(angle = 30, hjust = 1),
        legend.background = element_rect(fill = "#1e1e1e"),
        legend.text = element_text(color = "#cccccc")
      )
    ggplotly(p, tooltip = "text") %>%
      layout(paper_bgcolor = "#1e1e1e", plot_bgcolor = "#1e1e1e",
             legend = list(font = list(color = "#ccc")))
  })

  # ── VIZ 6: DISPERSIÓN energía vs valence ─────────────────────
  output$scatter_energy_valence <- renderPlotly({
    d <- df_filtrado() %>%
      filter(year >= input$scatter_years[1],
             year <= input$scatter_years[2],
             popularity >= input$scatter_pop)

    color_col <- input$scatter_color
    pal <- if (color_col == "macro_genre") genre_colors else
      c("2000s" = "#1DB954", "2010s" = "#3498DB", "2020s" = "#E74C3C")

    p <- ggplot(d, aes(x = energy, y = valence,
                        color = .data[[color_col]],
                        text = paste0("<b>", title, "</b><br>",
                                      artist, "<br>", year, "<br>",
                                      "Energía: ", energy, " | Positividad: ", valence))) +
      geom_point(alpha = 0.65, size = 2.2) +
      scale_color_manual(values = pal) +
      labs(x = "Energía (0–100)", y = "Positividad / Valence (0–100)", color = NULL) +
      theme_minimal(base_size = 12) +
      theme(
        plot.background  = element_rect(fill = "#1e1e1e", color = NA),
        panel.background = element_rect(fill = "#1e1e1e", color = NA),
        panel.grid.major = element_line(color = "#2e2e2e"),
        panel.grid.minor = element_blank(),
        axis.text  = element_text(color = "#cccccc"),
        axis.title = element_text(color = "#cccccc"),
        legend.background = element_rect(fill = "#1e1e1e"),
        legend.text = element_text(color = "#cccccc")
      )
    ggplotly(p, tooltip = "text") %>%
      layout(paper_bgcolor = "#1e1e1e", plot_bgcolor = "#1e1e1e",
             legend = list(font = list(color = "#ccc")))
  })

  # ── TABLA DT ─────────────────────────────────────────────────
  output$tabla_canciones <- renderDT({
    d <- df_filtrado() %>%
      select(
        Título    = title,
        Artista   = artist,
        Año       = year,
        Era       = era,
        Género    = macro_genre,
        Popularidad = popularity,
        Energía   = energy,
        Bailabilidad = danceability,
        Positividad = valence,
        BPM       = bpm,
        Acústica  = acousticness
      ) %>%
      arrange(desc(Popularidad))

    datatable(
      d,
      filter   = "top",
      rownames = FALSE,
      extensions = "Buttons",
      options = list(
        dom        = "Bfrtip",
        buttons    = list(list(extend = "csv",  text = "⬇ Descargar CSV",  filename = "analisis_spotify_2000_2023"),
                          list(extend = "excel", text = "⬇ Descargar Excel", filename = "analisis_spotify_2000_2023")),
        pageLength = 15,
        scrollX    = TRUE,
        language   = list(
          search      = "Buscar:",
          lengthMenu  = "Mostrar _MENU_ filas",
          info        = "Mostrando _START_ a _END_ de _TOTAL_ canciones",
          paginate    = list(previous = "Anterior", `next` = "Siguiente")
        )
      )
    ) %>%
      formatStyle("Popularidad",
                  background = styleColorBar(c(0, 100), "#1DB954"),
                  backgroundSize = "100% 80%",
                  backgroundRepeat = "no-repeat",
                  backgroundPosition = "center")
  })

} # /server