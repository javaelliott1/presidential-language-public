#how pres frame topics:
#ex.
#“Immigration” as:
#security issue
#economic issue
#humanitarian issue

library(dotenv)
library(tidyverse)
library(ellmer)

dotenv::load_dot_env()
OPENAI_API_KEY <- Sys.getenv('OPENAI_API_KEY')

segments <- list.files(path='data/',pattern='modern-texts-*',full.names=TRUE) |>
  map_dfr(read.csv)

extract_excerpts <- function(excerpts){
  #filing down the errors of the first pass
  e <- excerpts |> 
  rowwise() |> 
  mutate(
    excerpt = str_extract(
      content,
      regex(
        paste0(
          str_escape(start_hint),
          ".*?",
          str_escape(end_hint)
        ),
        dotall = TRUE   # allows . to match newlines
      )
    )
  ) |> 
  mutate(
    excerpt = if_else(is.na(excerpt),str_extract(
      content,
      regex(
        paste0(
          str_escape(substr(start_hint,1,10)),
          ".*?",
          str_escape(substr(end_hint,nchar(end_hint)-10,nchar(end_hint)))
        ),
        dotall = TRUE   # allows . to match newlines
      )
    ),excerpt)
  ) |> 
  mutate(
    excerpt = if_else(is.na(excerpt),str_extract(
      str_to_lower(content),
      regex(
        paste0(
          str_escape(substr(str_to_lower(start_hint),1,10)),
          ".*?",
          str_escape(substr(str_to_lower(end_hint),nchar(end_hint)-10,nchar(end_hint)))
        ),
        dotall = TRUE   # allows . to match newlines
      )
    ),excerpt)
  ) |> 
  mutate(
    excerpt = if_else(is.na(excerpt),str_extract(
      str_to_lower(content),
      regex(
        paste0(
          str_escape(substr(str_to_lower(start_hint),1,4)),
          ".*?",
          str_escape(substr(str_to_lower(end_hint),nchar(end_hint)-4,nchar(end_hint)))
        ),
        dotall = TRUE   # allows . to match newlines
      )
    ),excerpt)
  ) |> 
  mutate(
    excerpt = if_else(is.na(excerpt),str_extract(
      str_to_lower(content),
      regex(
        paste0(
          str_escape(substr(str_to_lower(start_hint),1,4)),
          ".*?",
          str_escape(substr(str_to_lower(end_hint),nchar(end_hint)-6,nchar(end_hint)-1))
        ),
        dotall = TRUE   # allows . to match newlines
      )
    ),excerpt)
  )


  e[e$start_hint == e$end_hint,]$excerpt <- e[e$start_hint == e$end_hint,]$start_hint

  e
}

excerpts <- extract_excerpts(segments)

 
type_framing_emote <- type_object(
  "Analyze a short political excerpt and identify framing lenses and explicit emotional tone. Do not infer beyond explicitly supported language.",
  framing_lenses = type_array(
    type_string(
      "Framing lens (1–2 words). Identify the interpretive angle used (e.g., 'security', 'economic', 'humanitarian', 'moral', 'governance'). Max 2 items."
    )
  ),
  emotion = type_array(
    type_string(
      "Explicitly signaled emotion (only if clearly stated in text). Allowed: anger, fear, hope, pride, sadness, urgency, reassurance, optimism, frustration. Max 3 items; empty if none."
    )
  )
)

sys_fe_prompt <- readLines("prompts/frame-emote-prompt.md", warn = FALSE)

chat = ellmer::chat_openai(
    system_prompt = sys_fe_prompt,
    api_key       = OPENAI_API_KEY,
    model         = 'gpt-5-mini-2025-08-07'
)

processed_FE <- ellmer::batch_chat_structured(
  chat,
  prompts = as.list(excerpts[3001:6297,]$excerpt),
  type    = type_framing_emote,
  #max_active = 10
  path    = 'data/frame-emote-tmp-3001-6297.json'
)

bind_cols(excerpts[3001:6297,],processed_FE) |> 
  unnest(framing_lenses) |> 
  unnest(emotion) |> write.csv('data/frame-emote-3001-6297.csv')
