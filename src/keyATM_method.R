#install.packages("keyATM")
library(keyATM)
library(tidyverse)

presdata     <- read_csv("data/allpresdocuments.csv")
# example structure
key_words <- list(
  Crime = c("incarceration","sentencing","law","justice","policing","police","prosecute","officer","drug","gun","trafficking"),
  Environment = c(
    "climate","emissions","pollution","renewable","conservation","energy","land","ocean","sea","native"),
  Healthcare = c("insurance","patients","medicare","coverage","hospital"),
  Foreign = c(
    "diplomacy","treaty","alliance","sanctions","sovereignty","defense","military","war","trade","arms","security","nuclear"
  ),
  Class_Jobs = c(
    "wages","labor","union","employment","unemployment","workers","jobs","income","occupation"
  ),
  Taxation = c(
    "tax","revenue","deduction","fiscal"
  ),
  War_Defense = c(
    "war","defense","military","veterans","service","forces","troops","lives","homeland"
  )
)

obama_content <- presdata |> 
  filter(president == "Barack Obama") |>
  rename(text = content) |> 
  select(text) |> 
  mutate(
    text = stringr::str_trim(text),
    text = stringr::str_squish(text),
    text = stringr::str_to_lower(text),
    text = stringr::str_c(text, " ENDOFSTATEMENT")
  ) |> 
  tidytext::unnest_tokens(word, text) |>
  anti_join(tidytext::stop_words,by="word") |> 
  mutate(
    doc_id  = cumsum(str_detect(word,"endofstatement"))
  ) |> 
  filter(word != "endofstatement") |> 
  group_by(doc_id) |> 
  summarise(text = paste(word, collapse = " "))

out <- keyATM(docs = keyATM_read(texts=obama_content,check=T),
              model = "base",
              no_keyword_topics = 7,
              keywords = key_words)


phi <- out$phi |> t()
# get top words per topic
top_words <- lapply(colnames(phi), function(topic_name) {
  col <- phi[, topic_name]
  ord <- order(col, decreasing = TRUE)
  
  tibble(
    topic = topic_name,
    word  = rownames(phi)[ord][1:100]
  )
}) |> bind_rows() |> 
  group_by(topic) |> 
  mutate(row = row_number()) |>
  pivot_wider(
    names_from = topic,
    values_from = word,
  ) |> select(-row)

#proportion of topics
topic_props <- colMeans(out$theta)
round(topic_props, 3)


tester <- presdata |> 
  filter(president=="Barack Obama") |> 
  bind_cols(out$theta)

combined <- tester |>
  rowwise() |>
  mutate(Label = prob_cols[which.max(c_across(all_of(colnames(out$theta))))]) |>
  ungroup() |> 
  select(title,content,Label)

