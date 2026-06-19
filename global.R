# ============================================================
#  global.R — Análisis de Spotify (2000–2023)
#  Carga, limpieza y preparación del dataset
# ============================================================

library(shiny)
library(shinydashboard)
library(ggplot2)
library(plotly)
library(dplyr)
library(tidyr)
library(DT)
library(shinyWidgets)

# ── Carga ────────────────────────────────────────────────────
df_raw <- read.csv("data/Best_Songs_on_Spotify_from_2000-2023.csv", sep = ";",
                   stringsAsFactors = FALSE, fileEncoding = "UTF-8")

# ── Limpieza de nombres de columnas ─────────────────────────
colnames(df_raw) <- trimws(colnames(df_raw))

# ── Filtro: solo canciones desde el año 2000 ─────────────────
df <- df_raw %>% filter(year >= 2000)

# ── Asignar era ──────────────────────────────────────────────
df <- df %>%
  mutate(era = case_when(
    year >= 2000 & year <= 2009 ~ "2000s",
    year >= 2010 & year <= 2019 ~ "2010s",
    year >= 2020             ~ "2020s"
  ))

# ── Agrupación de géneros (266 → ~10 macro-géneros) ──────────
df <- df %>%
  mutate(macro_genre = case_when(
    grepl("pop|dance pop|electropop|art pop|synth pop|indie pop|baroque pop|teen pop|candy pop|boy band|girl group|bubblegum", top.genre, ignore.case = TRUE) ~ "Pop",
    grepl("hip hop|rap|trap|drill|gangsta|crunk|bounce|chicago rap|atl hip hop|east coast|west coast", top.genre, ignore.case = TRUE) ~ "Hip Hop / Rap",
    grepl("r&b|soul|contemporary r&b|neo soul|british soul|quiet storm", top.genre, ignore.case = TRUE) ~ "R&B / Soul",
    grepl("rock|metal|punk|grunge|alternative|indie rock|emo|post-hardcore", top.genre, ignore.case = TRUE) ~ "Rock / Alternativo",
    grepl("reggaeton|latin|salsa|cumbia|bachata|regional mexicano|norteno|corrido|banda", top.genre, ignore.case = TRUE) ~ "Latino",
    grepl("k-pop|j-pop|korean|japanese", top.genre, ignore.case = TRUE) ~ "K-Pop / J-Pop",
    grepl("edm|electronic|house|techno|dubstep|drum and bass|trance|electro|big room|brostep", top.genre, ignore.case = TRUE) ~ "EDM / Electrónica",
    grepl("country|folk|americana|bluegrass", top.genre, ignore.case = TRUE) ~ "Country / Folk",
    TRUE ~ "Otros"
  ))

# ── Paleta de colores por género ─────────────────────────────
genre_colors <- c(
  "Pop"              = "#1DB954",
  "Hip Hop / Rap"    = "#E74C3C",
  "R&B / Soul"       = "#9B59B6",
  "Rock / Alternativo" = "#E67E22",
  "Latino"           = "#F1C40F",
  "K-Pop / J-Pop"    = "#FF69B4",
  "EDM / Electrónica"= "#3498DB",
  "Country / Folk"   = "#A0522D",
  "Otros"            = "#95A5A6"
)

# ── Colores globales del dashboard ───────────────────────────
COL_PRIMARY  <- "#1DB954"   # verde Spotify
COL_DARK     <- "#191414"   # negro Spotify
COL_ACCENT   <- "#FFFFFF"
COL_BG       <- "#121212"

# ── Resumen por año (para gráficos de línea) ─────────────────
df_year <- df %>%
  group_by(year) %>%
  summarise(
    energy       = mean(energy, na.rm = TRUE),
    danceability = mean(danceability, na.rm = TRUE),
    valence      = mean(valence, na.rm = TRUE),
    acousticness = mean(acousticness, na.rm = TRUE),
    speechiness  = mean(speechiness, na.rm = TRUE),
    bpm          = mean(bpm, na.rm = TRUE),
    popularity   = mean(popularity, na.rm = TRUE),
    n            = n(),
    .groups = "drop"
  )

# ── Resumen por era y género (para área apilada) ──────────────
df_era_genre <- df %>%
  group_by(era, macro_genre) %>%
  summarise(n = n(), .groups = "drop") %>%
  group_by(era) %>%
  mutate(pct = n / sum(n) * 100) %>%
  ungroup()
