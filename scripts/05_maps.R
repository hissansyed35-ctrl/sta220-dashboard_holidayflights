# scripts/05_map_data.R
# Purpose: download U.S. state outlines and save them for the dashboard map.

library(tidyverse)
library(sf)
library(tigris)

# Download state outlines --------------------------------------------

# cb = TRUE: the simple cartographic boundary file (workbook 3.3)
states_raw <- states(cb = TRUE, year = 2022)

# Keep the 50 states, DC, and Puerto Rico ----------------------------

# shift_geometry() can only move Alaska, Hawaii, and Puerto Rico,
# so the smaller territories (Virgin Islands, Guam, etc.) are left
# off the map. They are still in the "pick your state" chart.
states_map <- states_raw |>
  filter(!STUSPS %in% c("VI", "GU", "AS", "MP")) |>
  select(STUSPS, NAME) |>
  shift_geometry()

# Checks -------------------------------------------------------------

# Expect 52 rows: 50 states + DC + Puerto Rico
dim(states_map)

# Key check: STUSPS (the 2-letter code) should be unique (expect 0 rows)
states_map |>
  st_drop_geometry() |>
  count(STUSPS) |>
  filter(n > 1)

# Which destination states will NOT appear on the map? (Expect VI and
# maybe other territories)
dest_states <- read_csv("app/data/dest_rates.csv") |>
  distinct(DEST_STATE_ABR)

dest_states |>
  anti_join(st_drop_geometry(states_map),
            by = c("DEST_STATE_ABR" = "STUSPS"))

# Look at it ---------------------------------------------------------

ggplot(states_map) +
  geom_sf()

# Save for the app ---------------------------------------------------

st_write(states_map, "app/data/states_map.gpkg", delete_dsn = TRUE)