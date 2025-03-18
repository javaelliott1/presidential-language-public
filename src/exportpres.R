library(tidyverse)
library(jsonlite)


pres_data <- fromJSON("~/data/pres/presidency.json", flatten = F)

as_tibble(pres_data) |>
  pivot_longer(everything(), names_to = "president", values_to = "vals") |>
  hoist(vals,category="category")

all_documents <- as_tibble(pres_data) |>
  pivot_longer(everything(), names_to = "president", values_to = "records") |>
  unnest_wider(records) |>
  unnest_longer(c(category, subcategory, title, pid, content, document_date))
# sum(table(all_documents$pid) >= 2) returns 0 so no repeats

# Making doctype column
# mark oral vs written vs debate documents
oral_categories <- sapply(names(pres_data), FUN = function(pres) unique(pres_data[[pres]]$Oral$category)) |>
  unlist(use.names = F) |>
  unique()

written_categories <- sapply(names(pres_data), FUN = function(pres) unique(pres_data[[pres]]$Written$category)) |>
  unlist(use.names = F) |>
  unique()

all_documents$doctype <- case_when(
  all_documents$category %in% oral_categories ~ "Oral",
  all_documents$category %in% written_categories ~ "Written",
  all_documents$category == "General Election" ~ "Debate",
)#leaves no NA values in column


write.csv(all_documents,file="allpresdocuments.csv",row.names=F)
