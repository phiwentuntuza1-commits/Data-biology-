# --- Boxplots with individual data points overlaid ---
# Shows the group distribution (boxplot) AND every participant's data point

library(ggplot2)
library(dplyr)
library(tidyr)

# Read data
samples <- read.csv("data/group_b_menstruation/00_sample_ids_period.csv")
luminex <- read.csv("data/group_b_menstruation/02_luminex_period.csv")
flow <- read.csv("data/group_b_menstruation/03_flow_cytometry_period.csv")

# Merge sample info with luminex data
df <- samples %>%
  left_join(luminex, by = "sample_id")

# Order time points logically
df$time_point <- factor(df$time_point,
  levels = c("week_prior", "onset", "end_bleeding", "week_post")
)

# ---- Plot 1: All cytokines - boxplot + jitter ----
# One panel per cytokine, each showing boxplot with raw data on top
p1 <- ggplot(df, aes(x = time_point, y = conc, fill = arm)) +
  # Boxplot (no outliers — we'll show them as dots instead)
  geom_boxplot(outlier.shape = NA, alpha = 0.3, position = position_dodge(width = 0.8)) +
  # Individual data points (jitter + dodge to avoid overlap)
  geom_point(aes(color = arm), size = 1.8, alpha = 0.7,
             position = position_jitterdodge(jitter.width = 0.2, dodge.width = 0.8)) +
  scale_y_log10() +
  scale_fill_manual(
    values = c("birth_control" = "#E78AC3", "no_birth_control" = "#66C2A5"),
    labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
  ) +
  scale_color_manual(
    values = c("birth_control" = "#C75A8C", "no_birth_control" = "#3A8F6F"),
    labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
  ) +
  facet_wrap(~cytokine, scales = "free_y", ncol = 4) +
  labs(
    title = "Cytokine levels across the menstrual cycle",
    subtitle = "Boxplot = group distribution  |  Dots = individual samples",
    x = "Time point",
    y = "Concentration (log scale)",
    fill = "Study arm",
    color = "Study arm"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom",
    strip.text = element_text(face = "bold"),
    axis.text.x = element_text(angle = 30, hjust = 1)
  )

ggsave("plots/boxplot_jitter_all_cytokines.png", p1, width = 14, height = 10, dpi = 150)
print(p1)


# ---- Plot 2: One cytokine at a time, bigger & clearer ----
# Same thing but one plot per cytokine (more space, easier to read)
cytokines <- unique(df$cytokine)

for (cyto in cytokines) {
  
  df_cyto <- df %>% filter(cytokine == cyto)
  
  p <- ggplot(df_cyto, aes(x = time_point, y = conc, fill = arm)) +
    geom_boxplot(outlier.shape = NA, alpha = 0.3, 
                 position = position_dodge(width = 0.8)) +
    geom_point(aes(color = arm), size = 2.5, alpha = 0.8,
               position = position_jitterdodge(jitter.width = 0.15, dodge.width = 0.8)) +
    scale_y_log10() +
    scale_fill_manual(
      values = c("birth_control" = "#E78AC3", "no_birth_control" = "#66C2A5"),
      labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
    ) +
    scale_color_manual(
      values = c("birth_control" = "#C75A8C", "no_birth_control" = "#3A8F6F"),
      labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
    ) +
    labs(
      title = paste(cyto, "— individual values with group summary"),
      subtitle = "Box = middle 50% of data, line = median, dots = individual samples",
      x = "Time point",
      y = "Concentration (log scale)",
      fill = "Study arm",
      color = "Study arm"
    ) +
    theme_minimal(base_size = 14) +
    theme(
      plot.title = element_text(face = "bold"),
      legend.position = "bottom"
    )
  
  ggsave(paste0("plots/boxplot_jitter_", cyto, ".png"), p, width = 8, height = 5, dpi = 150)
  print(p)
}


# ---- Plot 3: Flow cytometry — boxplot + jitter for CD4 and CD8 ----
df_flow <- samples %>%
  left_join(flow, by = "sample_id")

df_flow$time_point <- factor(df_flow$time_point,
  levels = c("week_prior", "onset", "end_bleeding", "week_post"))

df_flow_long <- df_flow %>%
  pivot_longer(cols = c(cd4_t_cells, cd8_t_cells), 
               names_to = "cell_type", 
               values_to = "cell_count") %>%
  mutate(cell_type = recode(cell_type,
    cd4_t_cells = "CD4+ T cells (helper)",
    cd8_t_cells = "CD8+ T cells (killer)"
  ))

p3 <- ggplot(df_flow_long, aes(x = time_point, y = cell_count, fill = arm)) +
  geom_boxplot(outlier.shape = NA, alpha = 0.3, 
               position = position_dodge(width = 0.8)) +
  geom_point(aes(color = arm), size = 2.5, alpha = 0.7,
             position = position_jitterdodge(jitter.width = 0.15, dodge.width = 0.8)) +
  scale_fill_manual(
    values = c("birth_control" = "#E78AC3", "no_birth_control" = "#66C2A5"),
    labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
  ) +
  scale_color_manual(
    values = c("birth_control" = "#C75A8C", "no_birth_control" = "#3A8F6F"),
    labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
  ) +
  facet_wrap(~cell_type, scales = "free_y", ncol = 2) +
  labs(
    title = "T cell counts — individual values with group summary",
    subtitle = "Box = middle 50% of data, line = median, dots = individual samples",
    x = "Time point",
    y = "Cell count",
    fill = "Study arm",
    color = "Study arm"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )

ggsave("plots/boxplot_jitter_tcells.png", p3, width = 10, height = 5, dpi = 150)
print(p3)

cat("\n✅ All boxplot + individual-dot plots saved to plots/ directory!\n")