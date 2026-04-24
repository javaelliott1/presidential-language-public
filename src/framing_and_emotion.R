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
excerpts <- read.csv('data/modern_sotu_topics.csv')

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

sys_fe_prompt <- readLines("src/frame-emote-prompt.md", warn = FALSE)
sample_excerpts <- excerpts |> sample_n(10) |> select(president,category,document_date,title,excerpt,topic)

chat = ellmer::chat_openai(
    system_prompt = sys_fe_prompt,
    api_key       = OPENAI_API_KEY,
    model         = 'gpt-5.4-mini'
)

processed_FE <- ellmer::batch_chat_structured(
  chat,
  prompts = as.list(excerpts$excerpt),
  type    = type_framing_emote,
  #max_active = 10
  path    = 'data/frame-emote-tmp.json'
)

modern_sotu_full <- bind_cols(excerpts,processed_FE) |> unnest(framing_lenses) |> unnest(emotion)



modern_sotu_full |> 
  filter(topic == 'Crime') |> 
  ggplot(aes(x = framing_lenses,fill = emotion)) + 
  geom_histogram(stat='count') + 
  facet_wrap(. ~ president,scales='free_x') + 
  theme_minimal() + 
  theme(axis.text.x = element_text(angle = 45))
