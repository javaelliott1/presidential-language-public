library(tidyverse)

topicstance <-
  tribble(~topic_name,         ~stance_index, ~stance,
          # "healthcare",        1,             "The government should provide universal healthcare to all citizens.",
          # "healthcare",        2,             "The government should only assist in healthcare costs.",
          # "healthcare",        3,             "Only private entities should provide healthcare services.",
          # 
          # "environmentalism",  1,             "The environment needs to be protection via federal regulation.",
          # "environmentalism",  2,             "Our natural resources should be tapped for economic growth.",
          
          "healthcare",          1,             "The government should be involved"
          
  )


write.csv(topicstance, file="data/statementtopics.csv", row.names=F)
