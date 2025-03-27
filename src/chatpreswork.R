library(ellmer)
library(dotenv)
library(tidyverse)

#import
presdata     <- read_csv("data/allpresdocuments.csv")
topicstances <- read_csv("data/topicstances.csv")

  presdata |> 
  sample_n(100) |>
  View()

tester <- presdata |> 
  filter(subcategory == "State of the Union") |>
  group_by(president) |>
  sample_n(1) |>
  ungroup() |> 
  filter(president %in% c("Barack Obama","George W. Bush"))

###########################Schema Functions#####################################
create_schema <- function(...){
  type_object(
    "An assessment of a State of the Union address",
    estimate_political_party = type_string("Prediction of president's political party from text"),
    estimate_political_rating = type_integer("Please rate provided text on a scale from 1-5 where a score of 1 means highly 
conservative and 5 meaning highly liberal."),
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
    paste("Information about the ", topic, " topic if it is present"),
    topic_present = type_boolean(paste("true if the document contains discussion about ", topic)),
    topic_stance  = type_enum(paste("Classification of the document's stance on this topic if ", topic, " is present.
      Return 1 if ", stance_descriptions[1],
           " 2 if ", stance_descriptions[2],
           " 3 if ", stance_descriptions[3],
           " 4 if ", stance_descriptions[4],
           " 5 if ", stance_descriptions[5]
    ),
    values = as.character(seq(1,5)), required=F),
    topic_stance_explanation = type_string(paste("Justify your stance assessment in 1-2 sentences if ", topic, " is present"),
                                           required=F)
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

test_ratings <- tester |> 
  rowwise() |> 
  mutate(llmrating = list(chat$extract_data(content, type = final_schema, convert=F)))  

#Views

#not working. it doesn't like that topic_h and topic_u have same-named subcolumns
test_ratings |> 
  unnest_wider(llmrating) |>
  select(president,category,topic_healthcare,topic_unions) |>
  unnest_wider(starts_with("topic_")) |>
  View()



