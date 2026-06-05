# ============================================================
# Immune Cell Profiles — Menstruation Study (Group B)
# ============================================================
# This script loads the Menstruation study data and creates
# visualizations of immune cell types from flow cytometry.
# ============================================================

# ---- 1. Load libraries ----
# Install first time: install.packages(c("tidyverse", "ggbeeswarm", "here"))
library(tidyverse)
library(ggbeeswarm)
library(here)

# ---- 2. Load the data ----
sample_ids <- read_csv(here("data/group_b_menstruation/00_sample_ids_period.csv"))
metadata   <- read_csv(here("data/group_b_menstruation/01_participant_metadata_period.csv"))
flow_cyto  <- read_csv(here("data/group_b_menstruation/03_flow_cytometry_period.csv"))

# Join everything together
cells <- sample_ids |>
  left_join(metadata, by = c("pid", "arm")) |>
  left_join(flow_cyto, by = "sample_id")

# Quick look
glimpse(cells)

# ---- 3. All immune cell types (faceted overview) ----
# Reshape from wide to long format for faceting
immune_long <- cells |>
  pivot_longer(
    cols = c(cd45_positive, neutrophils, non_neutrophils,
             cd3_negative, cd3_positive, cd4_t_cells, cd8_t_cells),
    names_to  = "cell_type",
    values_to = "count"
  ) |>
  mutate(cell_type = recode(cell_type,
    cd45_positive   = "All immune (CD45+)",
    neutrophils     = "Neutrophils",
    non_neutrophils = "Non-neutrophils",
    cd3_negative    = "Non-T-cells (CD3-)",
    cd3_positive    = "T cells (CD3+)",
    cd4_t_cells     = "Helper T (CD4+)",
    cd8_t_cells     = "Killer T (CD8+)"
  ))

# Plot all at once
ggplot(immune_long, aes(x = time_point, y = count, fill = arm)) +
  geom_boxplot(alpha = 0.6, outlier.shape = NA) +
  geom_quasirandom(aes(color = arm), alpha = 0.5, width = 0.2, dodge.width = 0.75) +
  facet_wrap(~ cell_type, scales = "free_y", ncol = 3) +
  scale_fill_manual(values = c("birth_control" = "#E69F00", "no_birth_control" = "#56B4E9")) +
  scale_color_manual(values = c("birth_control" = "#E69F00", "no_birth_control" = "#56B4E9")) +
  labs(
    title    = "Immune cell profiles across the menstrual cycle",
    subtitle = "Comparing birth control vs no birth control",
    x        = "Time point",
    y        = "Cell count",
    fill     = "Arm",
    color    = "Arm"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

# ---- 4. T cells: CD4 vs CD8 side-by-side ----
t_cells <- cells |>
  pivot_longer(
    cols = c(cd4_t_cells, cd8_t_cells),
    names_to  = "t_subset",
    values_to = "count"
  ) |>
  mutate(t_subset = recode(t_subset,
    cd4_t_cells = "CD4+ helper T cells",
    cd8_t_cells = "CD8+ killer T cells"
  ))

ggplot(t_cells, aes(x = time_point, y = count, fill = arm)) +
  geom_boxplot(alpha = 0.6, outlier.shape = NA) +
  geom_quasirandom(aes(color = arm), alpha = 0.5, width = 0.2, dodge.width = 0.75) +
  facet_wrap(~ t_subset, scales = "free_y") +
  scale_fill_manual(values = c("birth_control" = "#E69F00", "no_birth_control" = "#56B4E9")) +
  scale_color_manual(values = c("birth_control" = "#E69F00", "no_birth_control" = "#56B4E9")) +
  labs(
    title = "T cell subsets by arm and time point",
    x     = "Time point",
    y     = "Cell count",
    fill  = "Arm",
    color = "Arm"
  ) +
  theme_minimal()

# ---- 5. Neutrophil ratio (inflammation indicator) ----
cells <- cells |>
  mutate(neutrophil_ratio = neutrophils / cd45_positive)

ggplot(cells, aes(x = time_point, y = neutrophil_ratio, fill = arm)) +
  geom_boxplot(alpha = 0.6, outlier.shape = NA) +
  geom_quasirandom(aes(color = arm), alpha = 0.6, width = 0.2, dodge.width = 0.75) +
  scale_fill_manual(values = c("birth_control" = "#E69F00", "no_birth_control" = "#56B4E9")) +
  scale_color_manual(values = c("birth_control" = "#E69F00", "no_birth_control" = "#56B4E9")) +
  labs(
    title    = "Neutrophil proportion of immune cells",
    subtitle = "Higher values may indicate more inflammation",
    x        = "Time point",
    y        = "Neutrophils / CD45+ cells",
    fill     = "Arm",
    color    = "Arm"
  ) +
  theme_minimal()