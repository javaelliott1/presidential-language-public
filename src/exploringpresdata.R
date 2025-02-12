library(tidyverse)
library(jsonlite)
library(dplyr)

pres_data<-fromJSON(file="data/pres/presidency.json",flatten=TRUE)

extract_documents <- function(president_name, documents) {
  written_docs <- documents$Written
  
  # Create a tibble for written documents
  written_tibble <- tibble(
    president = president_name,
    category = sapply(written_docs, function(doc) doc$category),
    subcategory = sapply(written_docs, function(doc) doc$subcategory),
    title = sapply(written_docs, function(doc) doc$title),
    pid = sapply(written_docs, function(doc) doc$pid),
    content = sapply(written_docs, function(doc) doc$content),
    document_date = sapply(written_docs, function(doc) doc$document_date)
  )
  
  return(written_tibble)
}

all_documents <- bind_rows(
  lapply(names(pres_data), function(president_name) {
    extract_documents(president_name, pres_data[[president_name]])
  })
)

#all_documents is now flattened data

table(all_documents$president)
table(all_documents$category)


#working stuff out
table(all_documents[all_documents$president=="Andrew Johnson",]$category)

doc_per_pres<-all_documents |> group_by(president) |> summarise(count=n())
cat_per_pres<-all_documents |> group_by(president,category) |> summarise(count=n()) |> arrange(president,category)

