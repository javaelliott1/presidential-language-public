library(ellmer)
library(dotenv)
library(tidyverse)
library(tidytext)
library(furrr)
library(ggrepel)

#import
presdata     <- read_csv("data/allpresdocuments.csv")
topicstances <- read_csv("data/specified_statement_topics.csv")

topicstances <- topicstances |> filter(topic_name == "environmentalism_protect") #walkthrough test edit
#Schema Creation################################################################
create_schema <- function(...){
   type_object(
   "An assessment of a couple sentences",
   ...
  )
}

create_dynamic_schema <- function(topic, topic_data) {
  stance_text <- topic_data |>
    filter(topic_name == topic) |>
    pull(stance)
  
  type_object(
    paste("Information about the `", topic, "` topic if it is present in the provided text. 
           DO NOT return anything if topic is not present."),
    
    topic_stance = type_enum(
      paste0("Agreeability score for the corresponding stance description",stance_text," 
              Use integers from -5 (strongly disagree) to 5 (strongly agree), with 0 = neutral.
              Return NA if it is irrelevant or otherwise unclear to rate the text in terms of the topic."),
      values = c(NA_character_,as.character(seq(-5,5,by=1))),
      required=F),
    
    topic_stance_explanation = type_string(
        paste("Justify your stance assessment in 1-2 sentences *if* `", topic, "` is present.
               A negative claim about one side does not necesarily imply a symmetric positive claim about the other."),
        required = T),
    
    .required = F)#for object
}
 

#Topic selection
unique_topics <- unique(topicstances$topic_name)

# Generate schemas dynamically
topic_schemas <- map(set_names(unique_topics, paste0("topic_", tolower(unique_topics))), 
                     function(topic) create_dynamic_schema(topic, topicstances))

# Apply to create_schema()
final_schema <- do.call(create_schema, topic_schemas)
#End Schema Creation###############################################
classify_text <- function(sentence,...){
  chat <- chat_openai(model = "gpt-4.1-mini",seed=123,api_args=list("temperature"=0))
  list(chat$extract_data(sentence, type = final_schema, convert=F))
}

#######################Presidential Subcategory Walk############################## 
#Using which subcategory documents (increased for more document_date coverage)
addresses <- c("State of the Union","Annual Messages (written SOTU) ", "Inaugural","major to the Nation")
plan(multisession, workers = 3)

set.seed(653245)
modern_addr_test_by_pres <- presdata |> 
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
  group_by(president) |>
  group_split()

#walkthrough president-split test data for SOTUs + other
walk(modern_addr_test_by_pres, function(pres_df) {
  
  pres_val <- pres_df$president[1]
  
  # classification
  modern_addr_result <- pres_df |> 
    rowwise() |> 
    future_pmap(classify_text, .progress = TRUE)
  
  # processing
  modern_addr_estimates <- pres_df |>
    bind_cols(tibble(llmrating = modern_addr_result)) |> 
    unnest(llmrating) |>
    unnest_wider(llmrating) |>
    unnest_wider(starts_with("topic_"), names_sep = "_")
  
  topic <- modern_addr_estimates |> select(last_col())
  
  if(!all(is.na(topic))) {
  modern_addr_estimates <- modern_addr_estimates |>
    pivot_longer(
      cols = contains("topic_stance"),
      names_to = c('topic','temp'),
      names_pattern = "topic_(.*)_topic_(.*)"
    ) |> 
    pivot_wider(
      names_from = 'temp',
      values_from = 'value'
    ) |> 
    unnest(c(stance, stance_explanation)) |> 
    left_join(topicstances, by = c("topic" = "topic_name")) |> 
    group_by(topic) |> 
    mutate(
      description = stance.y,
      stance.x = as.numeric(stance.x),
      stance_explanation = as.character(stance_explanation)
    ) |> 
    select(-stance.y) |> 
    rename(stance = stance.x)
  }
  # Save per-year output
  write_csv(modern_addr_estimates, paste0("data/walkthrough/modern_addr_estimates_", pres_val, ".csv"))
})
###################### Remarks Walk ############################################

set.seed(653245)
modern_addr_test_by_remark <- presdata |> 
  filter(category =="Remarks",
         year(document_date) >= 1901) |>
  unnest_tokens(output = sentence, input = content, token = "sentences") |>
  mutate(group = (row_number() - 1) %/% 5 + 1) |>
  group_by(group) |>
  mutate(groupsentence = str_c(sentence, collapse = " ")) |>
  ungroup() |> 
  distinct(groupsentence,.keep_all = T) |> 
  select(-sentence) |>
  rename(sentence=groupsentence) |>
  group_by(yr = year(document_date)) |>
  group_split()

#91,93,95,103 have the error issue.
modern_addr_test_by_remark_used <- modern_addr_test_by_remark[c(91,93,95,103)]
#walkthrough documentdate-split test data for REMARKS

plan(multisession, workers = 3)
walk(modern_addr_test_by_remark_used, function(doc_df) {
  
  doc_date <- doc_df$yr[1]
  
  #classification
  modern_addr_result <- doc_df |> 
    rowwise() |> 
    future_pmap(possibly(classify_text, otherwise = NA),
                .progress = TRUE)
  
  #processing
  modern_addr_estimates <- doc_df |>
    bind_cols(tibble(llmrating = modern_addr_result)) |> 
    unnest(llmrating) |>
    unnest_wider(llmrating) |>
    unnest_wider(starts_with("topic_"), names_sep = "_")
  
  topic <- modern_addr_estimates |> select(last_col())
  
  if(!all(is.na(topic))) {
    modern_addr_estimates <- modern_addr_estimates |>
      pivot_longer(
        cols = contains("topic_stance"),
        names_to = c('topic','temp'),
        names_pattern = "topic_(.*)_topic_(.*)"
      ) |> 
      pivot_wider(
        names_from = 'temp',
        values_from = 'value'
      ) |> 
      unnest(c(stance, stance_explanation)) |> 
      left_join(topicstances, by = c("topic" = "topic_name")) |> 
      group_by(topic) |> 
      mutate(
        description = stance.y,
        stance.x = as.numeric(stance.x),
        stance_explanation = as.character(stance_explanation)
      ) |> 
      select(-stance.y) |> 
      rename(stance = stance.x)
  }
  # Save per-year output
  write_csv(modern_addr_estimates, paste0("data/walkthrough/remarks/modern_addr_estimates_",doc_date, ".csv"))
})


###############end data transformation##########################################

#change remarks/president subfolder for groupings
modern_addr <- list.files(path = "data/walkthrough/remarks",
                          pattern = "*.csv", 
                          full.names = TRUE) |> map_dfr(read_csv)

presparty <- read_csv("data/presparties.csv")


modern_addr |>
  select(-topic_environmentalism_protect_1,-stance_index,-description) |>
  filter(abs(stance) > 4) |> View()

#time series- Environmentalism word containers
modern_addr |>
  mutate(
    has_issue = case_when(
      str_detect(sentence," park ") ~ "park",
      str_detect(sentence," deregulat") ~  "oil",
      str_detect(sentence," restrict") ~ "restrict",
      str_detect(sentence," foreign ") ~ "foreign",
      str_detect(sentence," domestic ") ~ "domestic",
      str_detect(sentence," climate chang") ~ "cc",
      TRUE ~ NA_character_
    )
  ) |>
  filter(!is.na(has_issue)) |> 
  ggplot(aes(x=stance,fill=has_issue)) +
  geom_histogram() + 
  scale_x_continuous(
    name   = "",
    limits = c(-5,5),
    breaks = seq(-5,5,by=1)
  ) +
  facet_grid(has_issue ~ . ) + 
  theme_minimal()
#time series- Environmentalism
modern_addr |>
  left_join(presparty,by=c("president"="president_name")) |> 
  filter(stance !=0)|>
  mutate(
    document_date = ymd(document_date),
  ) |> 
  ggplot(aes(x=document_date,
             y=stance,
             color=president_party,
             group=president)) +
  geom_hline(
    yintercept = 0,
    linetype   = "dashed",
    color      = "dimgray"
  ) + 
  geom_smooth(span=5,method='lm',formula='y ~ 1') +
  geom_point(alpha=0.1) +
  scale_x_date(
    name   = "",
    labels = scales::date_format(format="%y"),# (abbrev, 2-number year),
    breaks = seq(ymd("1901-01-01"),ymd("2016-12-01"),"4 years"),
    limits = c(ymd("1901-01-01"),ymd("2016-01-01"))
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
  labs(title= "Agreeability to stance on topic across political party",
       subtitle = paste("Across SOTU, Inaugural, and Major Addresses"))
