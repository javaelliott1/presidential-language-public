library(ellmer)
library(dotenv)
library(tidyverse)
library(tidytext)
library(furrr)

#import
presdata     <- read_csv("data/allpresdocuments.csv")
topicstances <- read_csv("data/statementtopics.csv")

#Schema Creation################################################################
create_schema <- function(...){
   type_object(
     "An assessment of a couple sentence",
#     estimate_political_party = type_string("Prediction of president's political party from the text"),
#     estimate_political_rating = type_integer("Please rate provided text on a scale from 1-5 where a score of 1 means highly 
# conservative and 5 meaning highly progressive. DO NOT return anything if uncertain on political ideology due to vagueness"),
#     estimate_political_rating_explanation = type_string("Provide a concise 1-2 sentence justification for the rating, focusing on key indicators in the text"),
#     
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

plan(multisession, workers = 3)

#Modern(1901 or later) SOTU large sample
modern_sotu_test <- presdata |> 
  filter(subcategory == "State of the Union",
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
  sample_frac(.05) |> # size of test
  ungroup()

####running chat
modern_sotu_result <-  modern_sotu_test|>
  rowwise() |>
  future_pmap(classify_text, .progress=T)
################

####working transformation
clean_list_column <- function(col) {
  ifelse(lengths(col) > 0, sapply(col, \(x) toString(as.character(x))), NA_character_)
}

modern_sotu_estimates <-modern_sotu_test |>
  bind_cols(tibble(llmrating = modern_sotu_result)) |> 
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
  group_by(sentence,topic) |>
  mutate(
    description = ifelse(!is.na(stance_explanation),row_number(),NA),
  ) |>
  ungroup() |>
  ##LEFT JOIN: inserting stance descriptions
  left_join(topicstances,
            by = c("topic" = "topic_name","description" = "stance_index")) |> 
  group_by(topic) |> 
  mutate(description = stance.y,
         stance.x    = as.numeric(stance.x),
         stance_explanation = as.character(stance_explanation)) |>
  select(-stance.y) |>
  rename(stance = stance.x)

write.csv(modern_sotu_estimates, file="data/modern_sotu_estimates.csv", row.names=F)
###############end data transformation##########################################

modern_sotu <- read_csv("data/modern_sotu_estimates.csv")
presparty <- read_csv("data/presparties.csv")
#time series

modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |> 
  group_by(document_date) |>
  mutate(
    avg_stance = mean(stance)
  ) |>
  ungroup() |> 
  ggplot(aes(x=document_date,y=avg_stance,color=president_party)) + 
  geom_point() +
  geom_line() +
  facet_grid(topic ~ .)

