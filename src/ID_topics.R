#per document, i want to know each topic spoken.
#for SOTUs & Addresses, have to break it up because they talk about a lot in the same speech.
#for debates, have to break it up for that AND get who is speaking (care only about president).
library(dotenv)
library(tidyverse)
library(ellmer)
library(jsonlite)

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

modern_inaugural_farewell <- modern |> 
  filter(subcategory %in% c("Inaugural",'Farewell','Farewell Addresses','Inaugural Addresses'))

modern_debate <- modern |> 
  filter(category == "General Election" | category == 'Debate')

modern_statements <- modern |> 
  filter(category == "Statement" | subcategory == 'Statement')

modern_texts <- bind_rows(
  modern_sotu,
  modern_inaugural_farewell,
  modern_debate,
  modern_statements
)

################# split within-document by topic  ####################
sys_prompt <- readLines("prompts/ID-topics-prompt.md", warn = FALSE)

type_split_and_classify <- type_object(
  "Return ONE JSON object per input. Split text into at most 10 segments and classify each segment.",
  segments = type_array(
    type_object(
      start_hint = type_string(
        "Verbatim first 5–10 words of the segment"
      ),
      end_hint = type_string(
        "Verbatim last 5–10 words of the segment"
      ),
      topic = type_string(
        "Short topic label (e.g. Foreign Affairs, Economy, Crime, etc.)"
      )
    )
  )
)

chat <- ellmer::chat_openai(
    system_prompt = sys_prompt,
    api_key   = OPENAI_API_KEY,
    model         = 'gpt-5-mini-2025-08-07'
)

processed <- ellmer::batch_chat_structured(
  chat,
  prompts = as.list(modern_texts[1201:1618,]$content),#1:400,401:800,801:1200,1201:1618
  type    = type_split_and_classify,
  #max_active = 10
  path    = 'data/ID-topics-tmp-texts-4.json'
)

'''
# -can ignore -
##### batch & process checks ############
bind_cols(modern_texts[1201:1618,],processed) |> unnest(segments) |> write.csv('data/modern-texts-1201-1618.csv')

path <- 'data/llm_output/modern-texts-401-800.jsonl'

parse_json_row <- function(x) {
  parts <- str_split(x, "(?<=\\})\\s*(?=\\{)")[[1]]
  map(parts, ~ fromJSON(.x))
}
t <- stream_in(file(path))$response$body |> 
  select(output) |> 
  unnest(output) |> 
  filter(type == 'message') |> 
  select(content) |> 
  unnest(content) |> 
  filter(type == 'output_text') |> 
  transmute(text = text)  |>  
  mutate(parsed = map(text, parse_json_row)) %>%
  unnest(parsed) |> unnest(parsed) |> select(-text)
v <- bind_cols(modern_texts[1:400,],t) |> 
  unnest(parsed)
write.csv(v,'data/modern-texts-1-400.csv')
'''

