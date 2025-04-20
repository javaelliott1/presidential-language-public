library(ellmer)
library(dotenv)
library(tidyverse)
library(tidytext)
library(furrr)

#import
presdata     <- read_csv("data/allpresdocuments.csv")


#Schema Creation################################################################
create_schema <- function(...){
  type_object("An assessment of a text",
    estimate_economic_freedom = type_integer("Please rate the provided text on a scale from -5 to 5 
                                             where a score of -5 means strong support for minimal government regulation and high economic freedom (laissez-faire), 
                                             and a score of 5 means strong support for government regulation and intervention in the economy.
                                             DO NOT return anything if uncertain due to vagueness in the text. A 0 would imply a strongly neutral standpoint."
                                            ),
    estimate_moral_traditionalism = type_integer("Please rate the provided text on a scale from -5 to 5
                                                 where a score of -5 means strong support for traditional moral values and social norms (e.g., religion, family structure, patriotism),
                                                 and a score of 5 means strong support for moral pluralism and diverse lifestyles, values, and identities. 
                                                 DO NOT return anything if uncertain due to vagueness in the text. A 0 would imply a strongly neutral standpoint."
                                                 ),
    
    estimate_isolationism = type_integer("Please rate the provided text on a scale from -5 to 5 
                                         where a score of -5 means strong support for isolationism and limiting international engagement, 
                                         and a score of 5 means strong support for internationalism and active global involvement. 
                                         DO NOT return anything if uncertain due to vagueness in the text.  A 0 would imply a strongly neutral standpoint."
                                        ),
    
    estimate_stewardship = type_integer("Please rate the provided text on a scale from -5 to 5
                                        where a score of 1 means strong support for short-term economic gain or exploitation of resources,
                                        and a score of 5 means strong support for long-term stewardship, sustainability, and conservation of resources.
                                        DO NOT return anything if uncertain due to vagueness in the text. A 0 would imply a strongly neutral standpoint."
                                       ),
    estimate_explanation = type_string("Justify your assessment in 1-2 sentences per estimate. 
                                       Be specific about the language or ideas in the text that indicate the position on each scale."
                                       ),
    ...
  )
}

create_dynamic_schema <- function(topic, topic_data) {
  type_object(
    paste0("Information about the `", topic, "` topic if it is present in the provided text. DO NOT return anything if the topic is not present."),
    
    topic_stance = type_enum(paste0("Rate the level of **government responsibility** the text supports in the domain of `", topic, "` on a scale from -5 to +5,
             where a -5 indicates strong opposition to government involvement,
             and a 5 indicates strong support for government responsibility.
             A 0 indicates a neutral or unclear stance."
             ),
      values = as.character(seq(-5, 5, by = 1)),
      required = T
    ),
    
    topic_stance_explanation = type_string(paste("Justify your stance assessment in 1-2 sentences *if* the topic `", topic, "` is present. ",
            "Base your assessment on whether the text supports government action or believes responsibility should lie elsewhere (individuals or private sector)."),
      required = T
    ),

    .required = F
  )
}


#Topic selection
unique_topics <- c("healthcare","environmentalism","economy")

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

####running chat#######
modern_sotu_result <-  modern_sotu_test|>
  rowwise() |>
  future_pmap(classify_text, .progress=T)
#######################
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
  rename(govt_involvement = stance)

write.csv(modern_sotu_estimates, file="data/multidim_modern_sotu_estimates.csv", row.names=F)
##############Time series###############
modern_sotu <- read_csv("data/multidim_modern_sotu_estimates.csv")
presparty <- read_csv("data/presparties.csv")

#time series
modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  group_by(document_date) |>
  mutate(
    avg_stance = ifelse(!is.na(govt_involvement),mean(govt_involvement,na.rm=T),NA)
  ) |>
  ungroup() |>
  ggplot(aes(x=document_date,y=avg_stance,color=president_party)) + 
  geom_point() + 
  scale_color_manual(values = c("Republican" = "red", "Democratic" = "blue")) +
  facet_grid(topic ~ .)


modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  ggplot(aes(x=document_date,y=estimate_economic_freedom,color=president_party)) + 
  geom_point() + 
  scale_color_manual(values = c("Republican" = "red", "Democratic" = "blue")) 

modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  ggplot(aes(x=document_date,y=estimate_moral_traditionalism,color=president_party)) + 
  geom_point() + 
  scale_color_manual(values = c("Republican" = "red", "Democratic" = "blue"))

modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  ggplot(aes(x=document_date,y=estimate_isolationism,color=president_party)) + 
  geom_point() + 
  scale_color_manual(values = c("Republican" = "red", "Democratic" = "blue"))

modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  ggplot(aes(x=document_date,y=estimate_stewardship,color=president_party)) + 
  geom_point() + 
  scale_color_manual(values = c("Republican" = "red", "Democratic" = "blue"))
