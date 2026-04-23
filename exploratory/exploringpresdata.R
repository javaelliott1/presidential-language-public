library(tidyverse)
library(jsonlite)
library(tidytext)
library(viridis)

pres_data <- fromJSON("data/pres/presidency.json", flatten = F)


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

# what is this data?
#----------------
table(all_documents$president) # wash->obama2ndterm
#-------------------------------
table(all_documents$category)
# what kinds of categories are there?
subcat_per_cat <- all_documents |>
  group_by(category, subcategory) |>
  summarise(cnt = n())
#--------------
# fun searches:
#--------------
# documents per president
doc_per_pres <- all_documents |>
  group_by(president) |>
  summarise(count = n()) |>
  arrange(desc(count))

ggplot(doc_per_pres, aes(
  x    = factor(president, levels = rev(president)),
  y    = count,
  fill = ifelse(log(count) > 7, "Highest", "Others")
)) +
  geom_bar(stat = "identity") +
  coord_flip() +
  scale_fill_manual(values = c("Highest" = "orange", "Others" = "darkgrey")) +
  scale_y_continuous(trans = "log10", labels = scales::comma) +
  labs(title = "Number of Documents per President", x = "President", y = "Log Count", fill = "Top 14")


cat_per_pres <- all_documents |>
  group_by(president, category) |>
  summarise(count = n()) |>
  arrange(president, category)

# tariffmentionvisual
# grab documents where in content contains the word 'tariff'
tariff_mention <- all_documents |>
  filter(str_detect(content, regex("tariff", ignore_case = TRUE)))

toptariffmention <- names(sort(table(tariff_mention$president), decreasing = TRUE))[1:5]
tariff_mention |> ggplot(aes(x = factor(president, levels = names(sort(table(president), decreasing = F))))) +
  geom_bar(stat = "count", aes(fill = ifelse(president %in% toptariffmention, "top", "other"))) +
  coord_flip() +
  scale_fill_manual(values = c("top" = "orange", "other" = "darkgrey")) +
  labs(title = "Number of Tariff Mentions over Presidency", x = "President", y = "Count", fill = "Top 5")

# Count the number of docs per president per year and month
doc_by_yr <- all_documents |>
  mutate(year = format(as.Date(document_date), "%Y")) |>
  group_by(year) |>
  summarise(count = n())

ggplot(doc_by_yr, aes(x = as.Date(paste0(year, "-01-01")), y = count)) +
  geom_line() +
  geom_vline(xintercept = 1978, color = "red", linetype = "dashed") + # PRA Act 1978
  labs(
    title = "Document Count per Year",
    x     = "Year",
    y     = "Document Count"
  ) +
  scale_x_date(date_breaks = "8 years", date_labels = "%Y")

#---------------------------------

# avg. monthly document count
mo_doc_cnt <- all_documents |>
  mutate(yr_mo = format(as.Date(document_date), "%Y-%m")) |>
  group_by(category, yr_mo) |>
  summarise(cnt = n())

mo_doc_cnt$yr_mo <- as.Date(paste0(mo_doc_cnt$yr_mo, "-01"))
# Extract month as a factor with levels ordered from January to December
mo_doc_cnt$month <- factor(format(mo_doc_cnt$yr_mo, "%b"), levels = month.abb)

mo_doc_cnt |>
  group_by(category, month) |>
  summarise(avg_count = mean(cnt)) |>
  ggplot(aes(x = month, y = avg_count)) +
  geom_bar(stat = "identity", fill = "skyblue") +
  facet_grid(category ~ .) +
  labs(
    title = "Average Monthly Count of Documents",
    x     = "Month",
    y     = "Average Count"
  ) +
    theme_minimal()

#----------------------------------
# number of messages per president
documents_to_who <- all_documents |>
  group_by(president, category, subcategory) |>
  summarise(count = n())

# vetos per president
vetos_per_pres <- all_documents |> # these don't align with a google search
  filter(str_detect(subcategory, regex("veto", ignore_case = TRUE))) |>
  group_by(president) |>
  summarise(count = n()) |>
  arrange(count)


flag_keyword <- function(colname,query){
  str_detect({{colname}},regex(query,ignore_case=T))
}

keyword_matches<- all_documents |>
  mutate(
    has_vaccine        = flag_keyword(content,"vaccine|drug|booster|immuniz"),
    has_immigration    = flag_keyword(content, "immigr|border|asylum|migrant|deport"),
    has_healthcare     = flag_keyword(content,"healthcare|doctor|medic|prescrip|insuran|hospital"),
    has_scandal        = flag_keyword(content,"scandal|corrupt|fraud|bribe|cover[- ]?up"),
    has_war            = flag_keyword(content, "war|conflict|invasion|military|troop"),
    has_tariff         = flag_keyword(content,"tariff|trade[- ]?war|import|export|sanction"),
    has_race           = flag_keyword(content,"race|racism|ethnic|minority|discriminat"),
    has_party_mention  = flag_keyword(content,"democrat|republican|gop|liberal|conservative"),
    has_abortion       = flag_keyword(content, "abortion|pro[- ]?life|pro[- ]?choice|planned[- ]?parenthood"),
    has_gun_control    = flag_keyword(content,"gun|firearm|shooting|second[- ]?amendment"),
    has_climate_change = flag_keyword(content,"climate|carbon|conservation|global[- ]?warming|green[- ]?energy"),
    has_election       = flag_keyword(content, "vote|ballot|election|fraud|voter"),
    has_lgbtq           = flag_keyword(content,"lgbt|gay|marriage[- ]?equality"),
    has_tax            = flag_keyword(content,"tax|income[- ]?tax|corporate[- ]?tax|IRS|deduction"),
    has_free_speech    = flag_keyword(content,"speech|censor|ban|first[- ]?amendment"),
    has_diplomacy      = flag_keyword(content,"diplomacy|foreign[- ]?policy|alliance|embassy|treaty")
  ) #regex: word[and either - or a space]zero or more occurences

keyword_matches |> 
  summarise(across(starts_with("has_"), ~ sum(.))) |>
  pivot_longer(everything(), names_to = "keyword", values_to = "count") |>
  ggplot(aes(y = keyword, x = count)) +
  geom_bar(stat = "identity")


#time series
#-----------
keyword_matches |> 
  filter(category %in% c("Address","Messages","Proclamations")) |> #control for similar documents 1800s vs. present
  group_by(year=year(document_date)) |> 
  summarise(across(starts_with("has_"), ~ sum(.))) |>
  pivot_longer(cols = starts_with("has_"), names_to = "keyword", values_to = "count") |> 
  ggplot(aes(x = year, y = count, color = keyword)) + geom_line() + 
  facet_wrap(~ keyword, scales="free_y") +
  labs(title = "Keyword Matches Over Time", x = "Year", y = "Count") +
  theme_minimal()


keyword_matches |> 
  filter(category %in% c("Address","Messages","Proclamations")) |>
  group_by(year=year(document_date)) |>
  summarise(across(starts_with("has_"), ~ sum(.))) |>
  pivot_longer(cols = starts_with("has_"), names_to = "keyword", values_to = "count") |> 
  ggplot(aes(x = year, y = count, color = keyword)) + geom_line() +
  labs(title = "Keyword Matches Over Time", x = "Year", y = "Count") +
  theme_minimal()


#number of documents which mention a topic (unrestricted)
keyword_matches |>
  mutate(subcategory = ifelse(is.na(subcategory), category, subcategory)) |>
  group_by(year=year(document_date),subcategory) |>
  summarise(across(starts_with("has_"), ~ sum(.) )) |>
  pivot_longer(cols = starts_with("has_"), names_to = "keyword", values_to = "count") |>
  ggplot(aes(x = year, y = count,fill=keyword)) + geom_bar(stat='identity') +
  facet_wrap(~keyword)+
  labs(title = "Keyword Matches Over Time", x = "Year", y = "Count") +
  theme_minimal()

keyword_matches |> 
  group_by(president,category) |> 
  summarise(n=n(), 
            min_date = min(document_date),
            .groups="drop_last") |>
  mutate(min_date = min(min_date)) |>
  arrange(min_date,category) |>
  print(n=300)


#review document types(messages,proclamations,more common sets)
#messages: quick submissions or really long arguments/declarations
#proclamations: medium pieces of text
#executive order
#inaugural
#feels like an email/letter format.
keyword_matches |> #skim most consistent topics from next visual
  filter(category=="Messages") |>
  group_by(president)|>
  filter(n() > 0) |>
  sample_n(1) |>
  pull(content,president)

#measure length of texts
#subset to subcat types looking at ideological change (goal)
#to congress and veto especially
#subcategory consistency over time per pres. 
#presidential-congressional relationship? (goal)

#-----------


#proportion of specific documents which mention a topic bar chart
keyword_matches |>
  mutate(subcategory = ifelse(is.na(subcategory), category, subcategory)) |>
  group_by(year=year(document_date),subcategory) |>
  summarise(across(starts_with("has_"), ~ sum(.)/n() )) |>
  pivot_longer(cols=starts_with("has_"),names_to="keyword",values_to="count") |>
  ggplot(aes(x=year,y=count,fill=keyword)) + geom_bar(stat='identity') +
  facet_wrap(~ subcategory) + 
  labs(title = "Number of Topic Mentions Over Time Across Documents",
       x     = "Year",
       y     = "Number of Topic Mentions",
       fill  = "Topic") +
  theme_minimal() + 
  scale_fill_viridis(discrete=T)
#captures time of documentation
#values don't really matter which i would want to change




#groupby decade or president (first date & last date) or 4th year
#