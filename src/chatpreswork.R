library(ellmer)
library(dotenv)
library(tidyverse)
library(tidytext)
library(furrr)

#import
presdata     <- read_csv("data/allpresdocuments.csv")
topicstances <- read_csv("data/topicstances.csv")

tester <- presdata |> 
  filter(subcategory == "State of the Union") |>
  group_by(president) |>
  sample_n(1) |>
  ungroup() |> 
  filter(president %in% c("Barack Obama","George W. Bush"))

###########################Schema Functions#####################################
create_schema <- function(...){
  type_object(
    "An assessment of a sentence",  #State of the Union address",
    estimate_political_party = type_string("Prediction of president's political party from the text"),
    estimate_political_rating = type_integer("Please rate provided text on a scale from 1-5 where a score of 1 means highly 
conservative and 5 meaning highly liberal. DO NOT return anything if uncertain on political ideology due to vagueness"),
    estimate_political_rating_explanation = type_string("Provide a concise 1-2 sentence justification for the rating, focusing on key indicators in the text"),
    ...
  )
}

# dynamic 
create_dynamic_schema <- function(topic, topic_data) {
  #grab stance descriptions
  stance_descriptions <- topic_data |>
    filter(topic_name == topic) |>
    arrange(value) |>
    pull(describe)
  
  type_object(
    paste("Information about the `", topic, "` topic if it is present in the provided text. DO NOT return anything if topic is not present."),
    topic_stance  = type_enum(paste("Classification of the document's stance on this topic.
      Return 1 if ", stance_descriptions[1],
           " 2 if ", stance_descriptions[2],
           " 3 if ", stance_descriptions[3],
           " 4 if ", stance_descriptions[4],
           " 5 if ", stance_descriptions[5]
    ),
    values = as.character(seq(1,5)), required=T),
    topic_stance_explanation = type_string(paste("Justify your stance assessment in 1-2 sentences if ", topic, " is present. Additionally, quote the relevant text."),
                                           required=T),
    .required = FALSE
  )
}
################################################################################

unique_topics <- unique(topicstances$topic_name)

# Generate schemas dynamically
topic_schemas <- map(set_names(unique_topics,
                               paste0("topic_", tolower(unique_topics))), 
                     function(topic) create_dynamic_schema(topic, topicstances))

# Apply to create_schema()
final_schema <- do.call(create_schema, topic_schemas)
#######################End of schema creation###################################

#programmatic access to gpt
chat <- chat_openai(model = "gpt-4o-mini")

classify_text <- function(sentence,...){
  #list(sentence,11,"here's my explanation")
  list(chat$extract_data(sentence, type = final_schema, convert=F))
} #changing to create_schema to get only initial cols

plan(multisession, workers = 3)

set.seed(123)
small_test <- tester |> 
  unnest_tokens(output = sentence, input = content, token = "sentences") |>
  sample_n(5)

result <- small_test |>
  rowwise() |>
  future_pmap(classify_text) 

#small sentence tester
small_test |> 
  mutate(llmrating = result) |> 
  unnest(llmrating) |>
  unnest_wider(llmrating) |>
  #select(president,category,topic_healthcare,topic_unions) |> #comment out for full set of topics
  unnest_wider(starts_with("topic_"),names_sep = '_') |> 
  pivot_longer(
    cols = ends_with("topic_stance") |  
      ends_with("topic_stance_explanation"), 
    names_to = c("topic", ".value"),
    names_transform=~str_remove(.,".*_"),
    names_pattern = "(.*)_topic_(.*)"
  ) |>
  View("small tester")

############################separate##############################################
#by speech
# test_ratings <- tester |> 
#   rowwise() |> 
#   mutate(llmrating = list(chat$extract_data(content, type = final_schema, convert=F)))  

#Views
sentence_tester |> 
  unnest_wider(llmrating) |>
  #select(president,category,topic_healthcare,topic_unions) |> #comment out for full set of topics
  unnest_wider(starts_with("topic_"),names_sep = '_') |> 
  pivot_longer(
    cols = ends_with("topic_stance") |  
           ends_with("topic_stance_explanation"), 
    names_to = c("topic", ".value"),
    names_transform=~str_remove(.,".*_"),
    names_pattern = "(.*)_topic_(.*)"
  ) |>
  View("Stance Ratings for Tester")


