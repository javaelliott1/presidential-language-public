library(ellmer)
library(dotenv)
library(tidyverse)
library(tidytext)
library(furrr)
library(ggrepel)
library(yaml)

#import
presdata     <- read_csv("data/allpresdocuments.csv")
topicstances <- read_csv("data/specified_statement_topics.csv)")

#Schema Creation################################################################
create_schema <- function(...){
   type_object(
     "An assessment of a couple sentences",
#     estimate_political_party = type_string("Prediction of president's political party from the text"),
#     estimate_political_rating = type_integer("Please rate provided text on a scale from 1-5 where a score of 1 means highly 
# conservative and 5 meaning highly progressive. DO NOT return anything if uncertain on political ideology due to vagueness"),
#     estimate_political_rating_explanation = type_string("Provide a concise 1-2 sentence justification for the rating, focusing on key indicators in the text"),
   ...
  )
}

create_dynamic_schema <- function(topic, topic_data) {
  stance_descriptions <- topic_data |>
    filter(topic_name == topic) |>
    pull(stance)
  
  # Construct stance description text
  # 1. stance_1, i. stance_i ,...,  n. stance_n
  stance_text <- paste0(seq_along(stance_descriptions), ". ", stance_descriptions, collapse = "\n")
  
  type_object(paste("Information about the `", topic, "` topic if it is present in the provided text. DO NOT return anything if topic is not present."),
    topic_stance = type_array(
      "Agreeability score for the corresponding stance description. Use integers from -5 (strongly disagree) to 5 (strongly agree). 0 = neutral.",
      type_enum(paste0("Classify document's stance on this topic by providing an agreeability score
                           for each of the following stance descriptions:\n",
                           stance_text,
                           "\nReturn one score per description, in order."),
      values = as.character(seq(-5,5,by=1)), required=T),
    required=T),
    topic_stance_explanation = type_array(
      "Explanation for agreeability score for corresponding stance description.",
      type_string(
        paste("Justify your stance assessment in 1-2 sentences *if* `", topic, "` is present.
            A negative claim about one side does not necesarily imply a symmetric positive claim about the other."),
        required = T),
    required=T
    ),
    .required = F
  )
}


#Topic selection
unique_topics <- unique(topicstances$topic_name)

# Generate schemas dynamically
topic_schemas <- map(set_names(unique_topics,
                               paste0("topic_", tolower(unique_topics))), 
                     function(topic) create_dynamic_schema(topic, topicstances))

# Apply to create_schema()
final_schema <- do.call(create_schema, topic_schemas)
#End Schema Creation###############################################
classify_text <- function(sentence,...){
  chat <- chat_openai(model = "gpt-4.1-nano",seed=123,api_args=list("temperature"=0))
  list(chat$extract_data(sentence, type = final_schema, convert=F))
}


#Using which subcategory documents (increased for more document_date coverage)
addresses <- c("State of the Union","Annual Messages (written SOTU) ", "Inaugural","major to the Nation")
#Modern(1901 or later) SOTU/Inaugural/Major Address large sample
plan(multisession, workers = 3)
modern_addr_test <- presdata |> 
  filter(subcategory %in% addresses,
         year(document_date) >= 1901) |>
  unnest_tokens(output = sentence, input = content, token = "sentences") |>
  mutate(group = (row_number() - 1) %/% 5 + 1) |>
  group_by(group) |>
  mutate(groupsentence = str_c(sentence, collapse = " ")) |>
  ungroup() |> 
  distinct(groupsentence,.keep_all = T) |> 
  select(-sentence) |>
  rename(sentence=groupsentence) |> 
  group_by(document_date) |>
  sample_frac(.15) |> # size of test
  ungroup()

####running chat
modern_addr_result <-  modern_addr_test|>
  rowwise() |>
  future_pmap(classify_text, .progress=T)
################
modern_addr_estimates <-modern_addr_test |>
  bind_cols(tibble(llmrating = modern_addr_result)) |> 
  unnest(llmrating) |>
  unnest_wider(llmrating) |>
  unnest_wider(starts_with("topic_"), names_sep = "_") |> 
  pivot_longer(
    cols= contains("topic_stance"),
    names_to=c('topic','temp'),
    names_pattern = "topic_(.*)_topic_(.*)") |>
  pivot_wider(
              names_from='temp',
              values_from='value') |> 
  unnest(c(stance,stance_explanation)) |>
  ##LEFT JOIN: inserting stance descriptions
  left_join(topicstances,
            by = c("topic" = "topic_name")) |> #,"index" = "stance_index")) |> 
  group_by(topic) |> 
  mutate(description = stance.y,
         stance.x    = as.numeric(stance.x),
         stance_explanation = as.character(stance_explanation)) |>
  select(-stance.y) |>
  rename(stance = stance.x)

write.csv(modern_addr_estimates, file="data/modern_addr_estimates.csv", row.names=F)
###############end data transformation##########################################

modern_addr <- read_csv("data/modern_addr_estimates.csv")
presparty <- read_csv("data/presparties.csv")

#time series
modern_addr |>
  left_join(presparty,by=c("president"="president_name")) |> 
  group_by(document_date) |>
  mutate(
    avg_stance = mean(stance)
    
  ) |>
  ungroup() |> 
  ##ggplot
  ggplot(aes(x=document_date,
             y=avg_stance,
             color=president_party,
             group=president)) +
  geom_hline(
    yintercept = 0,
    linetype   = "dashed",
    color      = "dimgray"
  ) + 
  annotate(
    geom  = "text",
    x     = ymd("1932"),
    y     = 0 ,
    label = "GOAL",
    color = "dimgray"
  ) +
  geom_line() +
  geom_point() +
  scale_x_date(
    name   = "",
    labels = scales::date_format(format="%y"),# (abbrev, 2-number year),
    breaks = seq(ymd("1932-01-01"),ymd("2016-12-01"),"4 years"),
    limits = c(ymd("1934-01-01"),ymd("2016-01-01"))
  )  +
  scale_y_continuous(
    name   = "",
    limits = c(-5,5)
  ) +
  scale_color_manual(values = c("Republican" = "tomato", 
                                "Democratic" = "dodgerblue")) +
  facet_grid(topic ~ .) +
  theme_minimal() +
  coord_cartesian() + 
  labs(title= "Average agreeability to stance on topic across political party",
       subtitle = paste("Across SOTU, Inaugural, and Major Addresses"))

presdata |> 
  filter(subcategory %in% usable,
         year(document_date) >= 1901) |>
  ggplot(aes(x=document_date,fill=subcategory)) + geom_histogram()
