# ============================================================
# BOX PLOT TUTORIAL — Yogurt & Antibiotics Study
# ============================================================
# A box plot shows you the spread of your data at a glance:
#
#   ┌─────────────────┐
#   │       ∙         │  <- outlier (an unusual person/sample)
#   │  ┌───────────┐  │
#   │  │           │  │
#   │  │  ───      │  │  <- median (the "typical" value)
#   │  │           │  │
#   │  └───────────┘  │  <- "box" = middle 50% of people
#   │       ∙         │
#   └─────────────────┘
#
# ============================================================

library(tidyverse)

# --- STEP 1: Read in the data ---

samples    <- read_csv("data/group_a_yogurt/00_sample_ids_yogurt.csv")
participants <- read_csv("data/group_a_yogurt/01_participant_metadata_yogurt.csv")
qpcr       <- read_csv("data/group_a_yogurt/02_qpcr_results_yogurt.csv")
luminex    <- read_csv("data/group_a_yogurt/03_luminex_results_yogurt.csv")

# Join everything together
full_data <- samples %>%
  left_join(participants, by = c("pid", "arm")) %>%
  left_join(qpcr, by = "sample_id")

# Also join with immune markers (long format — 10 rows per sample)
full_data_long <- full_data %>%
  left_join(luminex, by = "sample_id")


# ============================================================
# EXAMPLE 1: Basic box plot (one variable)
# ============================================================

full_data %>%
  ggplot(aes(x = arm, y = qpcr_bacteria)) +
  geom_boxplot()

# Says: "Show me how total bacteria compare between the yogurt
# and unchanged diet groups, regardless of time point."


# ============================================================
# EXAMPLE 2: Box plot with fill color
# ============================================================

full_data %>%
  ggplot(aes(x = arm, y = qpcr_bacteria, fill = arm)) +
  geom_boxplot()

# fill = arm means each group gets a different color


# ============================================================
# EXAMPLE 3: Split by time point AND arm
# ============================================================

full_data %>%
  ggplot(aes(x = time_point, y = qpcr_bacteria, fill = arm)) +
  geom_boxplot()

# This is the key plot — shows before vs after antibiotics
# for both groups side by side.


# ============================================================
# EXAMPLE 4: Pretty version with labels and theme
# ============================================================

full_data %>%
  ggplot(aes(x = time_point, y = qpcr_bacteria, fill = arm)) +
  geom_boxplot(alpha = 0.6) +  # alpha = transparency (0 to 1)
  labs(
    title = "Total bacteria before and after antibiotics",
    subtitle = "Each box shows the spread of 25-26 participants",
    x = "Time point",
    y = "Total bacteria (qPCR)",
    fill = "Study group"
  ) +
  scale_fill_manual(values = c("yogurt" = "#E69F00", 
                                "unchanged_diet" = "#56B4E9")) +
  theme_minimal()


# ============================================================
# EXAMPLE 5: Box plot of L. crispatus (the "good" bacteria)
# ============================================================

full_data %>%
  ggplot(aes(x = time_point, y = qpcr_crispatus, fill = arm)) +
  geom_boxplot(alpha = 0.6) +
  labs(
    title = "L. crispatus levels",
    x = "Time point",
    y = "L. crispatus (qPCR)",
    fill = "Study group"
  ) +
  scale_fill_manual(values = c("yogurt" = "#E69F00", 
                                "unchanged_diet" = "#56B4E9")) +
  theme_minimal()


# ============================================================
# EXAMPLE 6: Box plot of a cytokine (immune marker)
# ============================================================

full_data_long %>%
  filter(cytokine == "IL-8") %>%
  ggplot(aes(x = time_point, y = conc, fill = arm)) +
  geom_boxplot(alpha = 0.6) +
  labs(
    title = "IL-8 (inflammation signal)",
    x = "Time point",
    y = "IL-8 concentration (pg/mL)",
    fill = "Study group"
  ) +
  scale_fill_manual(values = c("yogurt" = "#E69F00", 
                                "unchanged_diet" = "#56B4E9")) +
  theme_minimal()


# ============================================================
# EXAMPLE 7: Multiple cytokines in one plot (faceted)
# ============================================================

full_data_long %>%
  filter(limits == "within limits") %>%
  ggplot(aes(x = time_point, y = conc, fill = arm)) +
  geom_boxplot(alpha = 0.6) +
  facet_wrap(~cytokine, scales = "free_y") +
  labs(
    title = "All immune markers",
    x = "Time point",
    y = "Concentration (pg/mL)",
    fill = "Study group"
  ) +
  scale_fill_manual(values = c("yogurt" = "#E69F00", 
                                "unchanged_diet" = "#56B4E9")) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))


# ============================================================
# SAVE a plot to a PNG file
# ============================================================

p <- full_data %>%
  ggplot(aes(x = time_point, y = qpcr_bacteria, fill = arm)) +
  geom_boxplot(alpha = 0.6) +
  labs(title = "Total bacteria", x = "Time point", y = "Bacteria (qPCR)") +
  scale_fill_manual(values = c("yogurt" = "#E69F00", 
                                "unchanged_diet" = "#56B4E9")) +
  theme_minimal()

ggsave("my_boxplot.png", p, width = 8, height = 5)
# File will appear in your working directory