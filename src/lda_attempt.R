library(ellmer)
library(dotenv)
library(tidyverse)
library(tidytext)
#library(topicmodels)

source("src/anthropic_prompts.R")
source("src/topic_clusters.R")

#import
presdata     <- read_csv("data/allpresdocuments.csv")

#presidents <- c("Ronald Reagan", "Richard Nixon", "Bill Clinton", "George W. Bush", "Barack Obama")
#
#top_pres_words <- function(pres){
#  word_counts_obama <- presdata |>
#      filter(president == pres) |> 
#      select(president,content,pid) |> 
#      unnest_tokens(word,content) |> 
#      anti_join(stop_words, by="word") |> 
#      count(word,sort = T)
#  
#  word_counts_obama |> top_n(40) |> 
#    mutate(president = pres)
#}
#
#res <- map_dfr(presidents,top_pres_words) |> distinct()

graph_my_word <- function(word,pres){
  #word <- "energy"
  dat <- presdata |> 
    filter(president == pres) |>
    mutate(talks_word = str_detect(content, word)) |>
    group_by(month = month(document_date), year = year(document_date)) |> 
    count(talks_word) |> 
    mutate(perc = n / sum(n)*100,
           date = make_date(year,month,1)) |> 
    ungroup() |> 
    filter(talks_word == T) 
  
  p <- dat |> 
    ggplot(aes(x=date,y=perc)) + geom_line() + 
    theme_minimal() + 
    labs(
      x = "Date",
      y = paste0("Percentage of Documents Where '",word,"' Mentioned"),
      subtitle = paste0(pres, " Presidency")
    )
  
  list(dat,p)
}

#lapply(top_word_counts_obama$word,graph_my_word)
#healthcare_words <- c("medicine","hospital","nursing","patient","diagnosis","treatment","therapy","surgery","insurance","wellness")
#graph_my_word(word = paste(healthcare_words,collapse="|"),pres= "Barack Obama")



## expanding to LLMs ##

type_classifier <- type_object(
  "Claude's classification of the text.",
  overall_label = type_enum(
    values= c(
      "Progressive",
      "Liberal",
      "Centrist",
      "Conservative",
      "Far-Right",
      # special labels
      "Unknown",
      "Left",
      "Right"
    ),
    "Label given to text. Consider all the rules given! Should be a one-word answer of the label choices given.",
  ),
  overall_agreeability  = type_string("Agreeability with the label, measured from 0 (Coin flip decision) to 1 (Definite decision). A 0.5 would be a confident response. No percentages."),
  overall_explain       = type_string("Explanation to 'Why it isn't any other label'. Two sentences. Explanation to 'Why it is that label'. Two sentences. "),
  rank_labels = type_string("If the document goes over many topics with many opinions to label, here give rankings of the labels.
                            (e.g., Mostly Progressive, secondly Liberal, thirdly Centrist, some Unknown, not at all Conservative. not at all Far-Right. 
                             e.g., Mostly Centrist, Unknown). 'None' is a special, single-response here if the text is not clearly mentioning a political topic.")
)



classify_presidential_content <- function(word,pres){
  chat <- ellmer::chat_anthropic(
    model         = "claude-3-5-haiku-20241022",
    system_prompt = meta_prompt
  )
  
  #select data where word/word cluster is mentioned
  dat <- presdata |> 
    filter(president == pres) |>
    mutate(content = str_c("Speaker/Writer of Interest:", president, "        ",content)) |> 
    mutate(talks_word = str_detect(content, word)) |>
    filter(talks_word == T)
  
  
  #n is going to be high
  responses <- ellmer::batch_chat_structured(chat, prompts = as.list(dat$content), type=type_classifier,path="ellmer_path")
  
  dat |> cbind(responses)
  
}


#dat <- classify_presidential_content(crime_cluster,"Barack Obama")

responses <- read_csv("data/curr_obama_crime.csv")


dat_monthly <- presdata |> 
  filter(president == "Barack Obama") |>
  mutate(talks_word = str_detect(content, crime_cluster)) |>
  filter(talks_word == T) |> 
  cbind(responses) |> 
  mutate(month = floor_date(document_date,"month")) |> 
  count(month,overall_label) |>
  group_by(month) |> 
  mutate(prop = n/sum(n)) |> 
  ungroup()


df_centered <- dat_monthly |>
  group_by(month) |> 
  mutate(
    centered_prop = prop - mean(prop)
  ) |> 
  ungroup()




# Create November 1st of each even year
novembers <- make_date(year = seq(2008, 2016, by = 2), month = 11, day = 1)

df_centered |> 
  filter(year(month) != 2017) |> 
  ggplot(aes(x=as.Date(month),y=centered_prop,color=overall_label)) + 
  geom_hline(yintercept=0,lty = 'dashed', color = 'gray50',linewidth = 0.8) + 
  geom_vline(xintercept =novembers,color='black',lty='dashed') + 
  geom_point() + geom_smooth(se=F) + 
  scale_y_continuous(
    breaks= c(-0.5,0,0.5),
    labels = c("Less Common", "Average", "More Common")
  ) +  
  labs(
    title = "How each label share compares to the monthly average",
    subtitle = "In documents where healthcare mentioned",
    x = NULL,
    y = "Relative frequency compared to monthly average",
    color = "Label"
  ) + 
  theme_minimal() + 
  scale_color_manual(values = c(
    "Liberal" = "#0055A4",
    "Progressive" = "#5AE4EA",
    "Centrist" = "#EFD87B",
    "Conservative" = "#E81B23",
    "Far-Right" = "tomato"
  ))+ 
  facet_wrap(. ~ year(month),scales = "free_x")
