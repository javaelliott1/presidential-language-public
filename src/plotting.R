library(tidyverse)
library(forcats)

full <- list.files('data/',pattern='frame-emote-.*.csv',full.names = TRUE) |> 
  map_dfr(read.csv) |>  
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

emotion_order <-  c(
  "hope","optimism","reassurance","pride","urgency","sadness","frustration","anger","fear"
)
emotion_colors <- c(
  reassurance = "#009E73",#
  hope        = "#CC79A7",#
  fear        = "#0072B2",
  optimism    = "#E69F00", # 
  urgency     = "#D55E00",
  pride       = "#F0E442", # 
  frustration = "#7F7F7F",
  sadness     = "#56B4E9",
  anger       = "#000000"  
)

full |>
  mutate(
    topic = if_else(
      str_detect(topic, "Foreign Affairs"),
      "Foreign Affairs",
      topic
    ),
    emotion = fct_relevel(emotion, emotion_order)
  ) |>
  count(topic, emotion) |>
  ggplot(aes(x = emotion, y = topic)) +

  geom_point(
    aes(size = n, color = emotion),
    alpha = 0.9
  ) +

  scale_color_manual(
    values = emotion_colors,
    guide = "none"
  ) +

  scale_size_area(
    max_size = 12,
    name = "Count"
  ) +

  guides(
    size = guide_legend(
      override.aes = list(alpha = 0.9)
    )
  ) +

  labs(
    title = "Which Emotions Appear with Which Topics?",
    subtitle = "Across Public Addresses like Inaugural, Farewell, Fireside Chats, Saturday Radios & Social Media Posts",
    x = "Emotion",
    y = "Topic",
    size = "Count"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 30, hjust = 1),
    legend.position = "right"
  )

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
    title = "Foreign Affairs and Class Dynamics Dominate Presidential Addresses",
    subtitle = "Topic Share Across Presidencies",
    x = NULL,
    y = "Share of excerpts",
    fill = "Topic"
  ) +
  coord_flip() + 
  theme_minimal(base_size = 12)


full |>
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





###tester
library(tidyverse)
library(lubridate)
library(forcats)

df <- full |> mutate(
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
    )
  ) %>%
  filter(topic_major != "Other")

top_frames <- df %>%
  as.data.frame() |> 
  dplyr::count(frame_group, sort = TRUE) %>%
  slice_head(n = 9) %>%
  pull(frame_group)

df <- df %>%
  mutate(
    frame_group = if_else(frame_group %in% top_frames, frame_group, "Other frame"),
    topic_major = factor(topic_major, levels = c(
      "Class", "Crime", "Health", "Environmental", "Immigration", "Foreign Affairs"
    ))
  )


plot1_data <- df %>%
  count(president, topic_major, frame_group) %>%
  group_by(president, topic_major) %>%
  mutate(share = n / sum(n)) %>%
  ungroup()

ggplot(plot1_data, aes(x = share, y = fct_rev(president), fill = frame_group)) +
  geom_col(width = 0.8) +
  facet_wrap(~ topic_major, ncol = 2) +
  scale_x_continuous(labels = scales::percent_format()) +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "How presidents frame the same topics differently",
    subtitle = "Within each president-topic combination, bars show the share of excerpts using each framing lens",
    x = "Share of excerpts within topic",
    y = NULL,
    fill = "Framing lens",
    caption = "Topic variants collapsed to major topics; low-frequency framing labels grouped into 'Other frame'."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "bottom"
  )



plot2_data <- df %>%
  count(president, topic_major, emotion) %>%
  group_by(president, topic_major) %>%
  mutate(share = n / sum(n)) %>%
  ungroup()

ggplot(plot2_data, aes(x = share, y = fct_rev(president), fill = emotion)) +
  geom_col(width = 0.8) +
  facet_wrap(~ topic_major, ncol = 2) +
  scale_x_continuous(labels = scales::percent_format()) +
  scale_fill_brewer(palette = "RdYlBu") +
  labs(
    title = "Emotional intent varies by topic and presidency",
    subtitle = "Within each president-topic combination, bars show the emotional mix of excerpts",
    x = "Share of excerpts within topic",
    y = NULL,
    fill = "Emotion",
    caption = "Emotion labels are already well-bounded in the source data, so no lumping is needed."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "bottom"
  )

top_topic_frames <- df %>%
  count(topic_major, frame_group, sort = TRUE) %>%
  group_by(topic_major) %>%
  slice_max(n, n = 5, with_ties = FALSE) %>%
  ungroup()

plot3_data <- df %>%
  semi_join(top_topic_frames, by = c("topic_major", "frame_group")) %>%
  count(topic_major, frame_group, emotion) %>%
  group_by(topic_major, frame_group) %>%
  mutate(share = n / sum(n)) %>%
  ungroup()

ggplot(plot3_data, aes(x = share, y = fct_rev(frame_group), fill = emotion)) +
  geom_col(width = 0.8) +
  facet_wrap(~ topic_major, ncol = 2, scales = "free_y") +
  scale_x_continuous(labels = scales::percent_format()) +
  scale_fill_brewer(palette = "RdYlBu") +
  labs(
    title = "Emotional intent inside rhetorical frames",
    subtitle = "For each major topic, the top framing lenses are shown with their internal emotional mix",
    x = "Share of excerpts within framing lens",
    y = "Framing lens",
    fill = "Emotion",
    caption = "Only the top 5 framing lenses per topic are shown to keep the chart dense and legible."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "bottom"
  )
