library(tidyverse)

sotu <- read.csv('data/modern_sotu_full.csv') |> 
  mutate(
    document_date = as_date(document_date)
  ) |> select(-X.1,-X)

sotu |> 
  mutate(year = year(document_date)) |>
  count(president, year, topic) |>
  group_by(president, year) |>
  slice_max(n, n = 1, with_ties = FALSE) |>
  ggplot(aes(x = year, y = president, fill = topic)) +
  geom_tile(color = "white", linewidth = 0.3) +
  scale_fill_manual(values = c(
  "Other" = "grey85",
  "Health" = "#1b9e77",
  "Foreign Affairs" = "#d95f02",
  "Crime" = "#7570b3",
  "Environmental" = "#66a61e",
  "Class" = "#e7298a"
  )) +
  labs(
    title = "What each president emphasized over time",
    x = NULL, y = NULL, fill = "Dominant topic"
  ) +
  theme_minimal(base_size = 12)

sotu |> 
  rowwise() |> 
  mutate(topic = if_else(str_detect(topic,"Foreign Affairs"),"Foreign Affairs",topic)) |> 
  ungroup() |> 
  count(president, topic, framing_lenses) |>
  group_by(president, topic) |>
  mutate(share = n / sum(n)) |>
  ggplot(aes(x = framing_lenses, y = fct_reorder(topic, share, .fun = max), fill = share)) +
  geom_tile(color = "white") +
  facet_wrap(~ president) + 
  labs(
    title = "How presidents framed the same topics differently",
    x = "Framing lens",
    y = "Topic",
    fill = "Share"
  ) +
  theme_minimal(base_size = 12) +
  theme(axis.text.x = element_text(angle = 35, hjust = 1))

sotu |>
  rowwise() |> 
  mutate(topic = if_else(str_detect(topic,"Foreign Affairs"),"Foreign Affairs",topic)) |> 
  ungroup() |> 
  count(topic, emotion) |>
  ggplot(aes(x = emotion, y = topic, size = n, color = n)) +
  geom_point(alpha = 0.8) +
  scale_color_viridis_c() +
  labs(
    title = "Which emotions appear with which topics",
    x = "Emotion",
    y = "Topic",
    size = "Count",
    color = "Count"
  ) +
  theme_minimal(base_size = 12)


sotu |> 
  rowwise() |> 
  mutate(topic = if_else(str_detect(topic,"Foreign Affairs"),"Foreign Affairs",topic)) |> 
  ungroup() |> 
  count(topic, emotion) %>%
  group_by(topic) %>%
  mutate(share = n / sum(n)) %>%
  ggplot(aes(emotion, topic, fill = share)) +
  geom_tile(color = "white") +
  scale_fill_viridis_c(labels = scales::percent) +
  theme_minimal()

sotu %>%
    rowwise() |> 
  mutate(topic = if_else(str_detect(topic,"Foreign Affairs"),"Foreign Affairs",topic)) |> 
  ungroup() |> 
  count(president, topic) %>%
  group_by(president) %>%
  mutate(share = n / sum(n)) %>%
  ggplot(aes(x = president, y = share, fill = topic)) +
  geom_col(position = "fill") +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Topic mix by president",
    x = NULL,
    y = "Share of excerpts",
    fill = "Topic"
  ) +
  theme_minimal(base_size = 12)
