#per document, i want to know each topic spoken.
#for SOTUs & Addresses, have to break it up because they talk about a lot in the same speech.
#for debates, have to break it up for that AND get who is speaking (care only about president).
library(dotenv)
library(tidyverse)
library(ellmer)

dotenv::load_dot_env()
OPENAI_API_KEY <- Sys.getenv('OPENAI_API_KEY')

pres <- read.csv('data/allpresdocuments.csv')
recent_presidents <- read.csv('data/recent_presidencies.csv') |> 
  as.data.frame() |> 
  select(-X,-fetch_status,-fetch_error,-content_source,-content_checked_at,-url) |> 
  rename(document_date = date) |> 
  mutate(
    document_date = mdy(document_date),
    subcategory = case_when(
      str_detect(title,'State of the Union') ~ "State of the Union",
      str_detect(title,'Statement on') ~ "Statement",
      str_detect(title,'Truth Social') ~ "Truth Social",
      str_detect(title,'Inaugural Address') ~ "Inaugural",
      str_detect(title,"Farewell Address") ~ "Farewell",
      str_detect(title,'Debate') ~ 'Debate',
      TRUE ~ NA),
    category    = case_when(
      str_detect(title,'Address|State of the Union|Truth|Tweet') ~ 'Address',
      str_detect(title,'Statements') ~ "Statement",
      str_detect(title,'Debate') ~ "Debate",
      TRUE ~ NA)
    )



modern <- pres |> #use modern presidents
  mutate(
    document_date = ymd_hms(document_date)
  ) |> 
  filter(document_date >= as_date("1933-03-04")) |> 
  filter(president != "Herbert Hoover") |>
  bind_rows(recent_presidents) |> 
  filter(!str_detect(title, "Joint Statement"))

################ what do I care about? ################
modern_sotu <- modern |> 
  filter(subcategory == 'State of the Union')


modern_statements <- modern |> 
  filter(category == 'Statement')




modern_address <- modern |> 
  filter(category == 'Address') |> 
  filter(!(subcategory %in% 
    c('State of the Union','at College Commencements',
      'to Foreign Legislatures','to the UN General Assembly',
      'Nomination Acceptance')))

modern_debate <- pres |> 
  filter(category == "General Election")

modern_texts <- bind_rows(modern_sotu,modern_address,modern_debate)

################# split within-document by topic  ####################
sys_prompt <- readLines("src/ID-topics-prompt.md", warn = FALSE)

type_split_and_classify <- type_object(
  "Split text into segments and classify each. Return at most 10 segments",
  segments = type_array(
    type_object(
      start_hint = type_string(
        "First 5–10 words appearing at the start of the segment (verbatim from input)"
      ),
      end_hint = type_string(
        "Last 5–10 words appearing at the end of the segment (verbatim from input)"
      ),
      topic = type_string("Topic label")
    )
  )
)

chat = ellmer::chat_openai(
    system_prompt = sys_prompt,
    api_key       = OPENAI_API_KEY,
    model         = 'gpt-5-mini'
)


processed <- ellmer::batch_chat_structured(
  chat,
  prompts = as.list(modern_address[501:600,]$content),
  type    = type_split_and_classify,
  #max_active = 10
  path    = 'data/ID-topics-tmp-address-7.json'
)



modern_sotu_topics <- bind_cols(modern_sotu,processed) |> 
  unnest(segments) |> 
  rowwise() |> 
  mutate(
    excerpt = str_extract(content, paste0(start_hint,".*?",end_hint))
  ) |> 
  ungroup()
############# checking ############

path <- 'data/llm_output/.jsonl'

t <- stream_in(file(path))
t <- t$response$body |> 
  select(output) |> 
  unnest(output) |> 
  filter(type == 'message') |> 
  select(content) |> 
  unnest(content) |> 
  select(text) |> 
  tibble()

v <- bind_cols(modern_debate,t) |> 
  mutate(parsed = map(text, \(x) fromJSON(x)$segments)) %>%
  unnest(parsed) |> select(-text)


