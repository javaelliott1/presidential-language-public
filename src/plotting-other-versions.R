library(tidyverse)
library(forcats)
library(ggrepel)


full <- read.csv("data/full-labelled.csv") |>
  mutate(document_date = as_date(document_date))

presidential_order <- full |>
  select(president, document_date) |>
  group_by(president) |>
  summarise(x = median(document_date), .groups = "drop") |>
  arrange(x) |>
  mutate(order = row_number())

pres_levels <- presidential_order |>
  arrange(order) |>
  pull(president)

df <- full |>
  mutate(
    president = factor(president, levels = pres_levels),
    topic_major = case_when(
      str_detect(topic, "^Foreign Affairs") ~ "Foreign Affairs",
      topic %in% c("Class", "Crime", "Health", "Environmental", "Immigration") ~ topic,
      TRUE ~ "Other"
    ),
    frame_group = case_when(
      framing_lenses %in% c("diplomatic", "diplomacy") ~ "diplomacy",
      framing_lenses %in% c("public health", "health", "healthcare") ~ "public health",
      framing_lenses %in% c("public safety", "law enforcement") ~ "public safety",
      framing_lenses %in% c("human rights", "rights") ~ "human rights",
      TRUE ~ framing_lenses
    ),
    emotion = str_trim(emotion)
  ) |>
  filter(topic_major != "Other")

top_frames <- df |>
  count(frame_group, sort = TRUE) |>
  slice_head(n = 9) |>
  pull(frame_group)

topic_levels <- c("Class", "Crime", "Health", "Environmental", "Immigration", "Foreign Affairs")

df <- df |>
  mutate(
    frame_group = if_else(frame_group %in% top_frames, frame_group, "Other frame"),
    topic_major = factor(topic_major, levels = topic_levels)
  )

# Optional shared palettes
frame_pal <- c(
  "economic" = "#1b9e77",
  "security" = "#d95f02",
  "governance" = "#7570b3",
  "moral" = "#e7298a",
  "humanitarian" = "#66a61e",
  "public health" = "#e6ab02",
  "diplomacy" = "#a6761d",
  "public safety" = "#666666",
  "human rights" = "#1f78b4",
  "Other frame" = "grey80"
)

emotion_pal <- c(
  "anger" = "#b2182b",
  "fear" = "#ef8a62",
  "frustration" = "#d6604d",
  "sadness" = "#8073ac",
  "urgency" = "#f46d43",
  "reassurance" = "#92c5de",
  "hope" = "#66bd63",
  "optimism" = "#1a9850",
  "pride" = "#3288bd"
)

# -------------------------------------------------------------------
# Plot 1: Framing composition by topic, across presidencies
# -------------------------------------------------------------------

plot1_data <- df |>
  count(president, topic_major, frame_group) |>
  group_by(president, topic_major) |>
  mutate(share = n / sum(n)) |>
  ungroup()

p1 <- ggplot(plot1_data, aes(x = share, y = president, fill = frame_group)) +
  geom_col(width = 0.8) +
  facet_wrap(~ topic_major, ncol = 2,scales='free_y') +
  scale_x_continuous(labels = scales::percent_format()) +
  scale_fill_manual(values = frame_pal, drop = FALSE) +
  labs(
    title = "How presidents frame the same topics differently",
    subtitle = "Within each president-topic combination, bars show the share of excerpts using each framing lens",
    x = "Share of excerpts within topic",
    y = NULL,
    fill = "Framing lens",
    caption = "Topic variants collapsed to major topics; low-frequency framing labels grouped into 'Other frame'. Presidents ordered chronologically."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "bottom"
  )

# -------------------------------------------------------------------
# Plot 2: Emotional composition by topic, across presidencies
# -------------------------------------------------------------------

plot2_data <- df |>
  count(president, topic_major, emotion) |>
  group_by(president, topic_major) |>
  mutate(share = n / sum(n)) |>
  ungroup()

p2 <- ggplot(plot2_data, aes(x = share, y = president, fill = emotion)) +
  geom_col(width = 0.8) +
  facet_wrap(~ topic_major, ncol = 2,scales='free_y') +
  scale_x_continuous(labels = scales::percent_format()) +
  scale_fill_manual(values = emotion_pal, drop = FALSE) +
  labs(
    title = "Emotional intent varies by topic and presidency",
    subtitle = "Within each president-topic combination, bars show the emotional mix of excerpts",
    x = "Share of excerpts within topic",
    y = NULL,
    fill = "Emotion",
    caption = "Emotion labels are shown directly from the source data. Presidents ordered chronologically."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "bottom"
  )

# -------------------------------------------------------------------
# Plot 3: Emotional mix inside the top framing lenses for each topic
# -------------------------------------------------------------------

top_topic_frames <- df |>
  count(topic_major, frame_group, sort = TRUE) |>
  group_by(topic_major) |>
  slice_max(n, n = 5, with_ties = FALSE) |>
  ungroup()

plot3_data <- df |>
  semi_join(top_topic_frames, by = c("topic_major", "frame_group")) |>
  count(topic_major, frame_group, emotion) |>
  group_by(topic_major, frame_group) |>
  mutate(share = n / sum(n)) |>
  ungroup()

p3 <- ggplot(plot3_data, aes(x = share, y = fct_rev(frame_group), fill = emotion)) +
  geom_col(width = 0.8) +
  facet_wrap(~ topic_major, ncol = 2, scales = "free_y") +
  scale_x_continuous(labels = scales::percent_format()) +
  scale_fill_manual(values = emotion_pal, drop = FALSE) +
  labs(
    title = "Emotional intent inside rhetorical frames",
    subtitle = "For each topic, the most common framing lenses are shown with their internal emotional mix",
    x = "Share of excerpts within framing lens",
    y = "Framing lens",
    fill = "Emotion",
    caption = "Only the top 5 framing lenses per topic are shown to keep the chart legible."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "bottom"
  )

# -------------------------------------------------------------------
# Plot 4: PCA of presidential rhetoric across topic-frame-emotion profiles
# -------------------------------------------------------------------
# Idea:
# - Build a presidency-level feature vector from topic x frame x emotion combinations
# - Convert counts to within-president shares
# - Run PCA to find broad rhetorical styles
# - Plot presidents in 2D and label those furthest from the center

pca_features <- df |>
  mutate(feature = paste(topic_major, frame_group, emotion, sep = " | ")) |>
  count(president, feature) |>
  group_by(president) |>
  mutate(share = n / sum(n)) |>
  ungroup() |>
  select(president, feature, share) |>
  pivot_wider(names_from = feature, values_from = share, values_fill = 0)

pca_mat <- pca_features |>
  column_to_rownames("president") |>
  as.matrix()

pca_fit <- prcomp(pca_mat, center = TRUE, scale. = TRUE)

pca_scores <- as_tibble(pca_fit$x[, 1:2], rownames = "president") |>
  left_join(presidential_order, by = "president") |>
  mutate(
    president = factor(president, levels = pres_levels),
    dist_from_center = sqrt(PC1^2 + PC2^2),
    standout = rank(-dist_from_center, ties.method = "first") <= 6
  )

var_explained <- summary(pca_fit)$importance[2, 1:2] * 100

p4 <- ggplot(pca_scores, aes(x = PC1, y = PC2)) +
  geom_hline(yintercept = 0, color = "grey85", linewidth = 0.4) +
  geom_vline(xintercept = 0, color = "grey85", linewidth = 0.4) +
  geom_point(aes(size = dist_from_center, color = order), alpha = 0.9) +
  geom_text_repel(
    data = \(d) d |> filter(standout),
    aes(label = president),
    size = 3.5,
    box.padding = 0.35,
    point.padding = 0.2,
    max.overlaps = Inf
  ) +
  scale_color_viridis_c(
    option = "plasma",
    breaks = presidential_order$order,
    labels = presidential_order$president,
    guide = "none"
  ) +
  scale_size_continuous(range = c(2.5, 7), guide = "none") +
  labs(
    title = "Which presidents sound rhetorically distinct?",
    subtitle = "PCA on each presidency's topic-frame-emotion profile; distance from the center marks rhetorical distinctiveness",
    x = paste0("PC1 (", round(var_explained[1], 1), "% of variance)"),
    y = paste0("PC2 (", round(var_explained[2], 1), "% of variance)"),
    caption = "Each point is a presidency represented by the share of excerpts in each topic x framing x emotion combination."
  ) +
  theme_minimal(base_size = 12)

##########################
# PCA loadings: which topic-frame-emotion combinations define each axis?

loadings_df <- as_tibble(pca_fit$rotation[, 1:4], rownames = "feature") |>
  separate(feature, into = c("topic_major", "frame_group", "emotion"), sep = " \\| ") |>
  mutate(
    abs_PC1 = abs(PC1),
    abs_PC2 = abs(PC2),
    abs_PC3 = abs(PC3),
    abs_PC4 = abs(PC4)
  )

# Top positive and negative loadings for PC1
pc1_top_pos <- loadings_df |>
  arrange(desc(PC1)) |>
  slice_head(n = 15)

pc1_top_neg <- loadings_df |>
  arrange(PC1) |>
  slice_head(n = 15)

# Top positive and negative loadings for PC2
pc2_top_pos <- loadings_df |>
  arrange(desc(PC2)) |>
  slice_head(n = 15)

pc2_top_neg <- loadings_df |>
  arrange(PC2) |>
  slice_head(n = 15)

loadings_df |>
  slice_max(abs_PC1, n = 20) |>
  mutate(
    label = paste(topic_major, frame_group, emotion, sep = " | "),
    label = fct_reorder(label, PC1)
  ) |>
  ggplot(aes(x = PC1, y = label, fill = PC1 > 0)) +
  geom_col(show.legend = FALSE) +
  scale_fill_manual(values = c("TRUE" = "#1b9e77", "FALSE" = "#d95f02")) +
  labs(
    title = "Largest PCA loadings on PC1",
    subtitle = "Topic-frame-emotion combinations most associated with the first rhetorical dimension",
    x = "Loading on PC1",
    y = NULL
  ) +
  theme_minimal(base_size = 12)

loadings_df |>
  slice_max(abs_PC2, n = 20) |>
  mutate(
    label = paste(topic_major, frame_group, emotion, sep = " | "),
    label = fct_reorder(label, PC2)
  ) |>
  ggplot(aes(x = PC2, y = label, fill = PC2 > 0)) +
  geom_col(show.legend = FALSE) +
  scale_fill_manual(values = c("TRUE" = "#7570b3", "FALSE" = "#e7298a")) +
  labs(
    title = "Largest PCA loadings on PC2",
    subtitle = "Topic-frame-emotion combinations most associated with the second rhetorical dimension",
    x = "Loading on PC2",
    y = NULL
  ) +
  theme_minimal(base_size = 12)

##########################
p1
p2
p3
p4