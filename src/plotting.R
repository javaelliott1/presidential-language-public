library(tidyverse)

sotu <- read.csv('data/modern_sotu_full.csv') |> 
  mutate(
    document_date = as_date(document_date)
  ) |> select(-X.1,-X)

presidential_order <- full |> 
  select(president,document_date) |> 
  group_by(president) |> 
  mutate(document_date = as_date(document_date)) |> 
  summarise(x = median(document_date)) |> 
  arrange(x) |>
  mutate(order = row_number())



sotu |>
  rowwise() |> 
  mutate(topic = if_else(str_detect(topic,"Foreign Affairs"),"Foreign Affairs",topic)) |> 
  ungroup() |> 
  group_by(topic) |> 
  count(emotion) |> 
  ungroup() |> 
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
  theme_minimal(base_size = 12) + 
  theme(axis.text.x = element_text(angle = 45))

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

full |> 
  rowwise() |> 
  mutate(topic = if_else(str_detect(topic,"Foreign Affairs"),"Foreign Affairs",topic)) |> 
  ungroup() |> 
  count(president, topic) %>%
  group_by(president) %>%
  mutate(share = n / sum(n)) %>%
  rowwise() |> 
  mutate(
    order = presidential_order[presidential_order$president == president,'order'] |> pull()
  ) |>  ungroup() |> 
  ggplot(aes(x = reorder(president,order), y = share, fill = topic)) +
  geom_col(position = "fill") +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Topic mix by president",
    subtitle = "Across Public Addresses",
    x = NULL,
    y = "Share of excerpts",
    fill = "Topic"
  ) +
  coord_flip() + 
  theme_minimal(base_size = 12)


sotu |>
  group_by(president) |> 
  count(emotion) |> 
  ungroup() |> 
  rowwise() |> 
  mutate(
    order = presidential_order[presidential_order$president == president,'order'] |> pull()
  ) |>  ungroup() |> 
  ggplot(aes(x=reorder(president,order),y=n,fill=emotion)) + 
  geom_col(position='fill') + coord_flip() + 
  theme_minimal() + 
  labs(
    title = 'Emotional Share Across Presidents',
    subtitle = "What the speaker wanted audience to feel",
    x = "Share %",
    y = 'President',
    fill = 'Emotion'
  )




