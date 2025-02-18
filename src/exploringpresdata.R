library(tidyverse)
library(jsonlite)
library(dplyr)
library(stringr)
library(ggplot2)
library(tidytext)


pres_data<-fromJSON(file="data/pres/presidency.json",flatten=TRUE)

# Define a function to extract documents for different categories
extract_documents <- function(president_name, documents, doc_category) {
  docs <- documents[[doc_category]]
  
  # Check if docs is NULL or empty
  if (is.null(docs) || length(docs) == 0) {
    return(tibble())
  }
  
  # Ensure all fields exist and are consistent
  tibble(
    president = president_name,
    category = sapply(docs, function(doc) as.character(doc$category)),
    subcategory = sapply(docs, function(doc) if (!is.null(doc$subcategory)) as.character(doc$subcategory) else NA),
    title = sapply(docs, function(doc) if (!is.null(doc$title)) doc$title else NA),
    pid = sapply(docs, function(doc) if (!is.null(doc$pid)) doc$pid else NA),
    content = sapply(docs, function(doc) if (!is.null(doc$content)) doc$content else NA),
    document_date = sapply(docs, function(doc) if (!is.null(doc$document_date)) doc$document_date else NA)
  )
}
categories<-c("Written","Oral","Debates","E.O.P.","OMB","Party Platforms")

# Extract documents for all categories and bind them together
all_documents <- bind_rows(
  lapply(names(pres_data), function(president_name) {
    bind_rows(lapply(categories, function(category) {
      extract_documents(president_name, pres_data[[president_name]], category)
    }))
  })
)

#what is this data?
#----------------
table(all_documents$president)#wash->obama2ndterm
#-------------------------------
table(all_documents$category)
#what kinds of categories are there?
subcat_per_cat<-all_documents |> group_by(category,subcategory) |> summarise(cnt=n())
#--------------
#fun searches:
#--------------
#documents per president
doc_per_pres<-all_documents |> 
  group_by(president) |> summarise(count=n()) |> arrange(desc(count))

ggplot(doc_per_pres, aes(x = factor(president, levels = rev(president)),
                         y = count,
                         fill = ifelse(log(count) > 7, "Highest", "Others"))) +
  geom_bar(stat = 'identity') + 
  coord_flip() +
  scale_fill_manual(values = c("Highest" = "orange", "Others" = "darkgrey")) +
  scale_y_continuous(trans = 'log10', labels = scales::comma) +
  labs(title = 'Number of Documents per President', x = 'President', y = 'Log Count',fill="Top 14")


cat_per_pres<-all_documents |> 
  group_by(president,category) |> summarise(count=n()) |> arrange(president,category)

#tariffmentionvisual
#grab documents where in content contains the word 'tariff'
tariff_mention <- all_documents |>
  filter(str_detect(content, regex("tariff", ignore_case = TRUE)))

toptariffmention<-names(sort(table(tariff_mention$president), decreasing=TRUE))[1:5]
tariff_mention |> ggplot(aes(x=factor(president, levels=names(sort(table(president), decreasing=F)))))+ 
  geom_bar(stat='count',aes(fill=ifelse(president %in% toptariffmention,"top","other"))) + 
  coord_flip() +
  scale_fill_manual(values=c("top"="orange","other"="darkgrey")) + 
  labs(title="Number of Tariff Mentions over Presidency",x="President",y="Count",fill="Top 5")

# Count the number of docs per president per year and month
doc_by_yr <- all_documents |>
  mutate(year = format(as.Date(document_date),"%Y")) |>
  group_by(year) |>
  summarise(count=n())

ggplot(doc_by_yr, aes(x = as.Date(paste0(year, "-01-01")), y = count)) +
  geom_line() +
  geom_vline(xintercept=1978,color='red',linetype='dashed')+#PRA Act 1978
  labs(title = "Document Count per Year",
       x = "Year",
       y = "Document Count") + 
  scale_x_date(date_breaks = "8 years", date_labels = "%Y")

#---------------------------------

#avg. monthly document count
mo_doc_cnt<-all_documents |>
        mutate(yr_mo = format(as.Date(document_date),"%Y-%m")) |>
        group_by(category,yr_mo) |>
        summarise(cnt=n())

mo_doc_cnt$yr_mo <- as.Date(paste0(mo_doc_cnt$yr_mo, "-01"))
# Extract month as a factor with levels ordered from January to December
mo_doc_cnt$month <- factor(format(mo_doc_cnt$yr_mo, "%b"), levels = month.abb)

mo_doc_cnt |> group_by(category,month) |>
  summarise(avg_count = mean(cnt)) |>
  ggplot(aes(x = month, y = avg_count)) +
      geom_bar(stat = "identity", fill = "skyblue") + 
      facet_grid(category ~ .) +
      labs(
        title = "Average Monthly Count of Documents",
        x = "Month",
        y = "Average Count"
      ) +
      theme_minimal()

#----------------------------------
#number of messages per president
documents_to_who<-all_documents |> 
  group_by(president,category,subcategory) |> 
  summarise(count=n()) 

#vetos per president
vetos_per_pres<-all_documents |> #these don't align with a google search
  filter(str_detect(subcategory, regex("veto", ignore_case = TRUE))) |>
  group_by(president) |>
  summarise(count=n()) |>
  arrange(count)

#topics

crime<-all_documents |> filter(str_detect(content,regex("crime",ignore_case=TRUE)))
healthcare<-all_documents|> filter(str_detect(content,regex("healthcare",ignore_case=TRUE)))
vaccine<-all_documents |> filter(str_detect(content,regex("vaccine",ignore_case=TRUE)))
immigration<-all_documents |> filter(str_detect(content,regex("immigra",ignore_case=TRUE)))
scandal<-all_documents |> filter(str_detect(content,regex("scandal",ignore_case=TRUE)))

keyword_metadata<-cbind(count=c(nrow(crime),nrow(healthcare),nrow(vaccine),nrow(immigration),nrow(scandal),nrow(tariff_mention)),
      topic=c("crime","healthcare","vaccine","immigration","scandal","tariff"))
