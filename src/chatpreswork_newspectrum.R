library(ellmer)
library(dotenv)
library(tidyverse)
library(tidytext)
library(furrr)

#import
presdata     <- read_csv("data/allpresdocuments.csv")
topicstances <- read_csv("data/topicstances.csv")

#Schema Creation################################################################
create_schema <- function(...){
  type_object(
    "An assessment of a sentence",
    estimate_political_party = type_string("Prediction of president's political party from the text"),
    estimate_political_rating = type_integer("Please rate provided text on a scale from 1-5 where a score of 1 means highly 
conservative and 5 meaning highly progressive. DO NOT return anything if uncertain on political ideology due to vagueness"),
    estimate_political_rating_explanation = type_string("Provide a concise 1-2 sentence justification for the rating, focusing on key indicators in the text"),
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
    topic_stance_explanation = type_string(
      paste("Justify your stance assessment in 1-2 sentences *if* `", topic, "` is present.
            A negative claim about one side does not necesarily imply a symmetric positive claim about the other."),
      required = T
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
  #list(sentence,11,"here's my explanation")   FOR TESTING.
  #can replace type= create_schema() for just first questions
  chat <- chat_openai(model = "gpt-4.1-nano",seed=123,api_args=list("temperature"=0))
  list(chat$extract_data(sentence, type = final_schema, convert=F))
}

#Testing#######
plan(multisession, workers = 3)
big_test <- presdata |> 
  filter(subcategory == "State of the Union",
         president == "Barack Obama") |> 
  unnest_tokens(output = sentence, input = content, token = "sentences") |>
  mutate(group = (row_number() - 1) %/% 5 + 1) |>
  group_by(group) |>
  mutate(groupsentence = str_c(sentence, collapse = " ")) |>
  ungroup() |> 
  distinct(groupsentence,.keep_all = T) |> 
  select(-sentence) |>
  rename(sentence=groupsentence) |> 
  group_by(document_date) |>
  sample_n(15)

####running chat
big_result <- big_test |>
  rowwise() |>
  future_pmap(classify_text,.progress=T)
################


####working transformation
clean_list_column <- function(col) {
  ifelse(lengths(col) > 0, sapply(col, \(x) toString(as.character(x))), NA_character_)
}

obama_test <-big_test |>
  bind_cols(tibble(llmrating = big_result)) |> 
  unnest(llmrating) |>
  unnest_wider(llmrating) |>
  unnest_wider(starts_with("topic_"), names_sep = "_") |> 
  mutate(
    #turn list into string for pivoting ease
    across(ends_with("topic_stance"), clean_list_column)
  ) |> 
  pivot_longer(
    cols= contains("topic_stance"),
    names_to=c('topic','temp'),
    names_pattern = "topic_(.*)_topic_(.*)") |>
  pivot_wider(
              names_from='temp',
              values_from='value') |>
  #re-unnesting post-pivots
  mutate(raw = str_split(stance, ",\\s*")) |>
  unnest(raw) |>
  group_by(sentence) |>
  mutate(
    description = ifelse(!is.na(stance_explanation),row_number(),NA),
    value = as.numeric(raw)
  ) |>
  select(-raw,-stance) |>
  ungroup() |> 
  ##LEFT JOIN: inserting stance descriptions
  left_join(topicstances,
            by = c("topic" = "topic_name","description" = "stance_index")) |>
  mutate(description = stance) |> 
  select(-description) |> View("debug")


write.csv(obama_test, file="data/obama_test.csv", row.names=F)

###debug once dataset made
obama <- read_csv("data/obama_test.csv")

