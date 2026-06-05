# --- Individual-level plots for Luminex cytokines ---
# Merges sample IDs with cytokine measurements, then plots each participant's data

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

# --- Plot 1: Individual dot plot for each cytokine ---
# Each dot = one sample from one participant, colored by study arm
# Uses log scale because cytokine concentrations vary a lot

p1 <- ggplot(df, aes(x = time_point, y = conc, color = arm)) +
  geom_jitter(size = 2.5, alpha = 0.7, width = 0.15) +
  scale_y_log10() +
  scale_color_manual(
    values = c("birth_control" = "#E78AC3", "no_birth_control" = "#66C2A5"),
    labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
  ) +
  facet_wrap(~cytokine, scales = "free_y", ncol = 4) +
  labs(
    title = "Individual cytokine levels across the menstrual cycle",
    subtitle = "Each dot = one sample from one participant  |  y-axis on log scale",
    x = "Time point",
    y = "Concentration",
    color = "Study arm"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom",
    strip.text = element_text(face = "bold"),
    axis.text.x = element_text(angle = 30, hjust = 1)
  )

ggsave("plots/individual_cytokines_dotplot.png", p1, width = 12, height = 8, dpi = 150)
print(p1)


# --- Plot 2: Spaghetti plot — track individual participants across time ---
# Pick one cytokine that shows interesting variation (IL-1a has lots of spread)
# Each line connects the same participant across time points

# First, get participants who have all 4 time points for a cleaner plot
cyto_of_interest <- "IL-1a"

df_cyto <- df %>%
  filter(cytokine == cyto_of_interest)

# Mark detection limits
df_cyto$detect_label <- ifelse(df_cyto$limits != "not_censored", 
  paste("⚠", df_cyto$limits), "")

p2 <- ggplot(df_cyto, aes(x = time_point, y = conc, 
                         group = pid, color = arm)) +
  geom_line(aes(group = pid), alpha = 0.4, linewidth = 0.6) +
  geom_point(size = 2.5, alpha = 0.8) +
  # Add labels for values above/below detection
  geom_text(aes(label = detect_label), 
            vjust = -0.8, size = 3, color = "gray40") +
  scale_y_log10() +
  scale_color_manual(
    values = c("birth_control" = "#E78AC3", "no_birth_control" = "#66C2A5"),
    labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
  ) +
  labs(
    title = paste("Individual trajectories —", cyto_of_interest),
    subtitle = "Each line = one participant tracked across time points",
    x = "Time point",
    y = "Concentration (log scale)",
    color = "Study arm"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )

ggsave("plots/spaghetti_IL1a.png", p2, width = 9, height = 6, dpi = 150)
print(p2)


# --- Plot 3: Flow cytometry — CD4 and CD8 T cells by arm and time point ---
df_flow <- samples %>%
  left_join(flow, by = "sample_id")

df_flow$time_point <- factor(df_flow$time_point,
  levels = c("week_prior", "onset", "end_bleeding", "week_post"))

# Reshape to long format for CD4 and CD8
df_flow_long <- df_flow %>%
  pivot_longer(cols = c(cd4_t_cells, cd8_t_cells), 
               names_to = "cell_type", 
               values_to = "cell_count") %>%
  mutate(cell_type = recode(cell_type,
    cd4_t_cells = "CD4+ T cells",
    cd8_t_cells = "CD8+ T cells"
  ))

p3 <- ggplot(df_flow_long, aes(x = time_point, y = cell_count, color = arm)) +
  geom_jitter(size = 2.5, alpha = 0.7, width = 0.15) +
  scale_color_manual(
    values = c("birth_control" = "#E78AC3", "no_birth_control" = "#66C2A5"),
    labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
  ) +
  facet_wrap(~cell_type, scales = "free_y", ncol = 2) +
  labs(
    title = "Individual CD4+ and CD8+ T cell counts",
    subtitle = "Each dot = one sample from one participant",
    x = "Time point",
    y = "Cell count",
    color = "Study arm"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )

ggsave("plots/individual_tcells.png", p3, width = 10, height = 5, dpi = 150)
print(p3)

cat("\n✅ All individual-level plots saved to plots/ directory\n")