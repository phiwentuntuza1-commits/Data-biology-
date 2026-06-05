# --- Plot: Samples by time point and arm ---
# This script reads the sample IDs CSV and creates two plots:
# 1. A bar chart showing number of samples per time point, grouped by arm
# 2. A participant-level grid showing who was sampled at each time point

library(ggplot2)
library(dplyr)

# Read the data
df <- read.csv("data/group_b_menstruation/00_sample_ids_period.csv")
str(df)

# --- Plot 1: Bar chart of sample counts ---
# Order the time points in a logical sequence
df$time_point <- factor(df$time_point,
  levels = c("week_prior", "onset", "end_bleeding", "week_post")
)

p1 <- ggplot(df, aes(x = time_point, fill = arm)) +
  geom_bar(position = "dodge", color = "black", width = 0.7) +
  labs(
    title = "Samples per time point by study arm",
    subtitle = "Data-biology workshop — group B menstruation",
    x = "Time point",
    y = "Number of samples",
    fill = "Study arm"
  ) +
  scale_fill_manual(
    values = c("birth_control" = "#E78AC3", "no_birth_control" = "#66C2A5"),
    labels = c("birth_control" = "Birth control", "no_birth_control" = "No birth control")
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )

# Save plot 1
ggsave("plots/sample_by_arm_timepoint.png", p1, width = 8, height = 5, dpi = 150)
print(p1)

# --- Plot 2: Participant-level grid ---
# Show which participants (pid) were sampled at which time points,
# faceted by arm
df2 <- df %>%
  mutate(
    sampled = 1,
    time_point = factor(time_point,
      levels = c("week_prior", "onset", "end_bleeding", "week_post")
    )
  )

p2 <- ggplot(df2, aes(x = time_point, y = pid)) +
  geom_tile(aes(fill = arm), color = "white", linewidth = 1) +
  geom_text(aes(label = sampled), color = "white", size = 3) +
  facet_wrap(~arm, ncol = 1) +
  labs(
    title = "Which participants were sampled at each time point?",
    subtitle = "Each tile = one sample collected",
    x = "Time point",
    y = "Participant"
  ) +
  scale_fill_manual(
    values = c("birth_control" = "#E78AC3", "no_birth_control" = "#66C2A5"),
    guide = "none"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    panel.grid = element_blank(),
    axis.text.y = element_text(size = 9)
  )

# Save plot 2
ggsave("plots/participant_grid.png", p2, width = 8, height = 6, dpi = 150)
print(p2)

cat("\n✅ Both plots saved to plots/ directory\n")