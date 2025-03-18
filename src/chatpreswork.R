library(ellmer)
library(dotenv)
library(tidyverse)

#import
presdata <- read_csv("data/allpresdocuments.csv")

presdata |> 
  sample_n(100) |>
  View()

tester <- presdata |> 
  filter(subcategory == "State of the Union") |>
  group_by(president) |>
  sample_n(1) |>
  ungroup() |> 
  filter(president %in% c("Barack Obama","George W. Bush"))

test_sotu <- tester |> 
  slice(1) |>
  pull(content)

ratings_schema <- type_object(
  "An assessment of a State of the Union address",
  estimate_political_party = type_string("Prediction of president's political party from text"),
  estimate_political_rating = type_integer("please rate provided text on a scale from 1-5 where a score of 1 means highly 
conservative and 5 meaning highly liberal."),
  estimate_political_rating_explanation = type_string("Justify your rating in 1-2 sentences."),
  topics = type_array(
    "List of political topics discussed during the speech.",
    items = type_object(
      "Political topic and its stance",
      topic_name = type_string("Name of topic"),
      topic_stance = type_enum("Pro or Against.",values = c("Pro","Against")), #tweak?
      topic_stance_explanation = type_string("Justify your stance assessment in 1-2 sentences.")
    )
  )
)

#programmatic access to gpt
chat <- chat_openai(model = "gpt-4o-mini")

chat$extract_data(test_sotu, type = ratings_schema)

test_ratings <- tester |> 
  rowwise() |> 
  mutate(llmrating = list(chat$extract_data(content, type = ratings_schema, convert=F)))  

test_ratings |> 
  unnest_wider(llmrating) |> 
  unnest_longer(topics) |> 
  unnest_wider(topics) |>
  View()


#chat$chat("americans have the right to own a gun and use it to defend themselves")