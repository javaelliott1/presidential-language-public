library(ellmer)
library(dotenv)
library(tidyverse)
library(tidytext)
library(furrr)

#import
presdata     <- read_csv("data/allpresdocuments.csv")


#Schema Creation################################################################
create_schema <- function(...){
  type_object("An assessment of a text. Pay extra attention to the scoring criteria.",
    estimate_economic_freedom = type_enum("Please rate the provided text on a scale from -5 to 5 
                                             where a *score of negative 5* means strong support for minimal government regulation and high economic freedom (laissez-faire), 
                                             and a *score of positive 5* means strong support for government regulation and intervention in the economy.
                                             DO NOT return anything if uncertain due to vagueness in the text. A 0 would imply a strongly neutral standpoint.",
                                          values = as.character(seq(-5, 5, by = 1)),
                                          required=F
                                          ),
    estimate_moral_traditionalism = type_enum("Please rate the provided text on a scale from -5 to 5
                                                 where a *score of negative 5* means strong support for traditional moral values and social norms (e.g., religion, family structure, patriotism),
                                                 and a *score of positive 5* means strong support for moral pluralism and diverse lifestyles, values, and identities. 
                                                 DO NOT return anything if uncertain due to vagueness in the text. A 0 would imply a strongly neutral standpoint.",
                                                 values = as.character(seq(-5, 5, by = 1)),
                                                 required=F
                                                 ),
    
    estimate_isolationism = type_enum("Please rate the provided text on a scale from -5 to 5 
                                         where a *score of negative 5* means strong support for isolationism and limiting international engagement, 
                                         and a score of positive 5 means strong support for internationalism and active global involvement. 
                                         DO NOT return anything if uncertain due to vagueness in the text.  A 0 would imply a strongly neutral standpoint.",
                                        values = as.character(seq(-5, 5, by = 1)),
                                        required=F
                                      ),
    
    estimate_stewardship = type_enum("Please rate the provided text on a scale from -5 to 5
                                        where a *score of negative 5* means strong support for short-term economic gain or exploitation of resources,
                                        and a *score of positive 5* means strong support for long-term stewardship, sustainability, and conservation of resources.
                                        DO NOT return anything if uncertain due to vagueness in the text. A 0 would imply a strongly neutral standpoint.",
                                     values = as.character(seq(-5, 5, by = 1)),
                                     required=F
                                       ),
    estimate_explanation = type_string("Justify your assessment per estimate in 4-5 sentence. 
                                       Be specific about the language or ideas in the text that indicate the position on each scale.",
                                       required=T),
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
#create tester######################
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

#GOVT INVOLVEMENT#######################
modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  group_by(document_date) |>
  mutate(
    avg_stance = ifelse(!is.na(govt_involvement),mean(govt_involvement,na.rm=T),NA)
  ) |>
  ungroup() |>
  ggplot(aes(x=document_date,y=avg_stance,color=president_party)) + 
  geom_hline(
    yintercept = 0,
    linetype   = "dashed",
    color      = "dimgray"
  ) + 
  
  annotate(
    geom  = "text",
    x     = ymd("1932-01-01"),
    y     = 0 ,
    label = "NEUTRAL",
    color = "dimgray"
  ) +
  geom_point() + 
  scale_x_date(
    name   = "",
    labels = scales::date_format(format="%y"),# (abbrev, 2-number year),
    breaks = seq(ymd("1932-01-01"),ymd("2016-12-01"),"4 years"),
    limits = c(ymd("1934-01-01"),ymd("2016-01-01"))
  )  +
  scale_y_continuous(
    name   = "Stance on Government Involvement",
    limits = c(-5,5)
  ) +
  scale_color_manual(values = c("Republican" = "tomato", "Democratic" = "#00AEF3")) +
  facet_grid(topic ~ .) + 
  theme_minimal() + 
  coord_cartesian() +
  labs(
    title = "Opinion on Government Involvement in Economy, Environmentalism, and Healthcare, 1930-2016",
    subtitle = "Stance during State of the Union address on if government(yes+, no-) should be involved in topic"
  )

#ECONOMIC FREEDOM#######################
modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  group_by(document_date) |>
  mutate(
    estimate_mean_EC = mean(estimate_economic_freedom)
  ) |>
  ungroup() |>
  ggplot(aes(x=document_date,y=estimate_mean_EC,color=president_party)) + 
  geom_hline(
    yintercept=0,
    linetype='dashed',
    color='dimgray'
  ) +
  geom_point() + 
  scale_y_continuous(
    name   = "Stance on Economic Freedom",
    limits = c(-5,5)
  ) +
  scale_color_manual(values = c("Republican" = "tomato", "Democratic" = "#00AEF3")) +
  labs(
    title = 'Opinion on minimal government regulation and high economic freedom'
  )

#MORAL TRADITIONALISM#######################
modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  group_by(document_date) |>
  mutate(
    estimate_mean_MT = mean(estimate_moral_traditionalism)
  ) |>
  ungroup() |>
  ggplot(aes(x=document_date, y=estimate_mean_MT, color=president_party)) + 
  geom_hline(
    yintercept=0,
    linetype='dashed',
    color='dimgray'
  ) +
  geom_point() +
  scale_y_continuous(
    name   = "Stance on Moral Traditionalism",
    limits = c(-5,5)
  ) +
  scale_color_manual(values = c("Republican" = "tomato", "Democratic" = "#00AEF3")) +
  labs(
    title = 'Opinion on traditional moral values and social norms (e.g., religion, family structure, patriotism) '
  )

#ISOLATIONISM#######################
modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  group_by(document_date) |>
  mutate(
    estimate_mean_IS = mean(estimate_isolationism)
  ) |>
  ggplot(aes(x=document_date,y=estimate_mean_IS,color=president_party)) + 
  geom_hline(
    yintercept=0,
    linetype='dashed',
    color='dimgray'
  ) +
  geom_point() + 
  scale_y_continuous(
    name   = "Stance on Isolationism",
    limits = c(-5,5)
  ) +
  scale_color_manual(values = c("Republican" = "tomato", "Democratic" = "#00AEF3"))

#STEWARDSHIP#######################
modern_sotu |>
  left_join(presparty,by=c("president"="president_name")) |>
  group_by(document_date) |>
  mutate(
    estimate_mean_ST = mean(estimate_stewardship)
  ) |>
  ggplot(aes(x=document_date,y=estimate_mean_ST,color=president_party)) + 
  geom_hline(
    yintercept=0,
    linetype='dashed',
    color='dimgray'
  ) +
  geom_point() + 
  scale_y_continuous(
    name   = "Stance on Long-Term Stewardship",
    limits = c(-5,5)
  ) +
  scale_color_manual(values = c("Republican" = "tomato", "Democratic" = "#00AEF3"))

