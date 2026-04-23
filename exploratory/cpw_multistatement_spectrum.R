library(ellmer)
library(dotenv)
library(tidyverse)
library(tidytext)
library(furrr)

#import
presdata     <- read_csv("data/allpresdocuments.csv")
topicstances <- read_csv("data/multistance_topics.csv")

###########################Schema Functions#####################################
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

# dynamic 
create_dynamic_schema <- function(topic, topic_data) {
  #grab stance descriptions
  stance_descriptions <- topic_data |>
    filter(topic_name == topic) |>
    arrange(value) |>
    pull(describe)
  
  type_object(
    paste("Information about the `", topic, "` topic if it is present in the provided text. DO NOT return anything if topic is not present."),#reword for false positive/negative balance
    topic_stance  = type_enum(paste("Classification of the document's stance on this topic.
      Return 1 if ", stance_descriptions[1],
           " 2 if ", stance_descriptions[2],
           " 3 if ", stance_descriptions[3],
           " 4 if ", stance_descriptions[4],
           " 5 if ", stance_descriptions[5]
    ),
    values = as.character(seq(1,5)), required=T),
    topic_stance_explanation = type_string(paste("Justify your stance assessment in 1-2 sentences if ", topic, " is present. Keep in mind a negative claim about the one side spectrum does not imply a symmetrically high positivity of the opposite"),
                                           required=T),
    topic_stance_agreement   = type_enum(paste("Evaluate how well the document’s stance on ", topic, " agrees with the selected stance assessment if ",topic," topic is present.
Use a scale from -5 (strong disagreement) to 5 (strong agreement). 0 would be irrelevant or neutral."),
                                          values=as.character(seq(-5,5)),required=T),
    .required = FALSE
  )
}
################################################################################

unique_topics <- c("Environmentalism","Healthcare") #unique(topicstances$topic_name)  #CHANGED FOR EDITING

# Generate schemas dynamically
topic_schemas <- map(set_names(unique_topics,
                               paste0("topic_", tolower(unique_topics))), 
                     function(topic) create_dynamic_schema(topic, topicstances))

# Apply to create_schema()
final_schema <- do.call(create_schema, topic_schemas)
#######################End of schema creation###################################

#programmatic access to gpt
classify_text <- function(sentence,...){
  #list(sentence,11,"here's my explanation")   FOR TESTING.
  #can replace type= create_schema() for just first questions
  chat <- chat_openai(model = "gpt-4.1-mini",seed=123,api_args=list("temperature"=0))
  list(chat$extract_data(sentence, type = final_schema, convert=F))
}


##########################small testing ########################################

sotu_obama_bush_small_sample <- presdata |> 
  filter(subcategory == "State of the Union") |>
  group_by(president) |>
  sample_n(1) |>#grab only one sotu per pres
  ungroup() |> 
  filter(president %in% c("Barack Obama","George W. Bush")) |>
  #breaking SOTU into grouped sentences
  unnest_tokens(output = sentence, input = content, token = "sentences") |>
  #trying to grab 5 sentences
  mutate(group = (row_number() - 1) %/% 5 + 1) |>
  group_by(group) |>
  mutate(groupsentence = str_c(sentence, collapse = " ")) |>
  ungroup() |> 
  distinct(groupsentence,.keep_all = T) |> 
  select(-sentence) |>
  rename(sentence=groupsentence) |> 
  sample_n(5) #grab small number of grouped sentences

#parallelizing
plan(multisession, workers = 3)

set.seed(123)
small_result <- sotu_obama_bush_small_sample |>
  rowwise() |>
  future_pmap(classify_text, .progress = T) 
#per row ask about topics

#small sentence tester (nb this was changed to get per-sentence)
sotu_obama_bush_small_estimates <- sotu_obama_bush_small_sample |> 
  mutate(llmrating = small_result) |> 
  unnest(llmrating) |>
  unnest_wider(llmrating) |>
  unnest_wider(starts_with("topic_"),names_sep = '_') |> 
  pivot_longer(
    cols = ends_with("topic_stance") |  
      ends_with("topic_stance_explanation"), 
    names_to = c("topic", ".value"),
    names_transform=~str_remove(.,".*_"),
    names_pattern = "(.*)_topic_(.*)"
  ) |>
  select_if(~ any(!is.na(.)))

sotu_obama_bush_small_estimates |>
  group_by(topic,document_date) |>
  summarise(y = mean(as.numeric(stance),na.rm=T), .groups = "drop") |>
  #filter(!is.na(y)) |>
  ggplot(aes(x=document_date,
             y=y,
             color=as.factor(topic))) + 
  geom_point() + 
  facet_grid(. ~topic) + 
  theme(axis.text.x = element_text(angle = 45,hjust=1))

###############################big sample testing#################################

#across more SOTUs and sampling more sentences
plan(multisession, workers = 3)
sotu_obama_bush_large_sample <- presdata |> 
  filter(subcategory == "State of the Union",
         president %in% c("Barack Obama","George W. Bush")) |> 
  #form sotu's in sentence-groups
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

big_result <- sotu_obama_bush_large_sample |>
  rowwise() |>
  future_pmap(classify_text,.progress=T)

sotu_obama_bush_large_estimates <- sotu_obama_bush_large_sample |>
    bind_cols(tibble(llmrating = big_result)) |> 
      unnest(llmrating) |> 
      unnest_wider(llmrating) |> 
      #select(president,category,topic_healthcare,topic_unions) |> #comment out for full set of topics
      unnest_wider(starts_with("topic_"),names_sep = '_') |> 
      pivot_longer(
        cols = ends_with("topic_stance") |  
          ends_with("topic_stance_explanation") | ends_with("agreement"), 
        names_to = c("topic", ".value"),
        names_transform=~str_remove(.,".*_"),
        names_pattern = "(.*)_topic_(.*)"
      ) |>
      select_if(~ any(!is.na(.)))

#saving to not have to run chat again for large test
write.csv(sotu_obama_bush_large_estimates, file="data/multistatement_largetest.csv", row.names=F)


################## analysis

#working with saved file
lsample_obamabush <- read_csv("data/multistatement_largetest.csv")

#Time series, large test
lsample_obamabush |>
  group_by(topic,document_date) |>
   reframe(y = mean(stance,na.rm=T), 
           count = ifelse(is.na(y),NA,sum(!is.na(stance))),
           agree = mean(abs(agreement),na.rm=T)/5
  ) |>
  ggplot(aes(
    x=document_date,
    y=y,
    color=as.factor(topic),
    alpha=agree,
  )) + 
  geom_point(aes(size=count)) + 
  facet_grid(. ~topic) + 
  theme(axis.text.x = element_text(angle = 45,hjust=1))
