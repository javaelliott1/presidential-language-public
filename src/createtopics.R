library(tidyverse)

topicstance <-
  tribble(~topic_name,           ~value,            ~stance,                                        ~describe,
          "Healthcare",          1,                 "Full State Control",                           "The government owns and operates all healthcare facilities, and all services are fully funded and administered by the state.",
          "Healthcare",          2,                 "Single-Payer Universal Healthcare",            "A publicly funded system where the government provides healthcare to all citizens, but private providers may still operate.",
          "Healthcare",          3,                 "Mixed Public-Private System",                  "A blend of government-funded and private healthcare options, allowing individuals to choose between them.",
          "Healthcare",          4,                 "Privatized with Safety Net",                   "Mostly private healthcare with limited government support for low-income individuals.",
          "Healthcare",          5,                 "Pure Free Market",                             "No government involvement; all healthcare services are provided by private entities, with pricing dictated by supply and demand.",
          
          "Unions",              1,                 "Ban on Labor Unions",                          "All labor unions are illegal, and collective bargaining is prohibited.",
          "Unions",              2,                 "Severely Restricted Union Rights",             "Unions exist but face heavy legal restrictions on strikes and bargaining.",
          "Unions",              3,                 "Balanced Union and Employer Rights",           "Unions and businesses have equal bargaining power, with laws ensuring fair negotiations.",
          "Unions",              4,                 "Strong Union Rights",                          "Unions have extensive bargaining power, and laws protect workers' ability to organize.",
          "Unions",              5,                 "Syndicalism",                                  "Worker collectives control industries, and all economic decisions are made through unionized labor structures.",
          
          "LGBTQ",               1,                 "Criminalization of LGBTQ Identities",         "LGBTQ identities are illegal, with criminal penalties for same-sex relationships and gender nonconformity.",
          "LGBTQ",               2,                 "No Legal Protections",                        "LGBTQ people face legal discrimination with no recourse.",
          "LGBTQ",               3,                 "Don't Ask, Don't Tell",                       "LGBTQ individuals can exist quietly but face restrictions on expression and recognition.",
          "LGBTQ",               4,                 "Equal Rights",                                "LGBTQ individuals have the same legal rights as others, including marriage equality.",
          "LGBTQ",               5,                 "State-Supported LGBTQ Advocacy",              "Government actively promotes LGBTQ rights and representation in all areas of society.",
          
          "Taxation Levels",     1,                 "Minimal Taxation",                            "Government collects only the bare minimum to maintain basic functions.",
          "Taxation Levels",     2,                 "Low Taxes",                                   "Tax rates are generally low, with few government-funded services.",
          "Taxation Levels",     3,                 "Moderate Taxation",                           "A balance between taxes and government services.",
          "Taxation Levels",     4,                 "High Taxation",                               "Higher taxes fund extensive government programs.",
          "Taxation Levels",     5,                 "Maximum Taxation",                            "Very high tax rates to support a large welfare state.",
          
          "Tax Distribution",    1,                 "Regressive Tax System",                       "Taxes disproportionately burden lower-income individuals.",
          "Tax Distribution",    2,                 "Flat Tax",                                    "Everyone pays the same percentage of income in taxes.",
          "Tax Distribution",    3,                 "Moderate Progressive Tax",                    "Higher earners pay more in taxes, but with reasonable brackets.",
          "Tax Distribution",    4,                 "High Progressive Tax",                        "Significant taxation on higher earners and corporations to fund social programs.",
          "Tax Distribution",    5,                 "Wealth Redistribution",                       "Heavy taxation on wealth and income to fund universal social services.",
          
          "Race",                1,                 "Institutional Discrimination",                 "Explicitly anti-minority policies that enforce segregation or exclusion.",
          "Race",                2,                 "Colorblind Approach",                         "Race is ignored in policymaking, even when disparities exist.",
          "Race",                3,                 "Equal Opportunity but No Affirmative Action", "All individuals are treated equally under the law without special programs.",
          "Race",                4,                 "Targeted Equity Measures",                    "Policies address racial disparities through social programs and education.",
          "Race",                5,                 "Racial Reparations & Redistribution",         "Significant compensation and policies to redress historical racial injustices.",
          
          "Environmentalism",    1,                 "Radical Environmentalism",                     "Rapid elimination of fossil fuels, strict regulations, and state-led conservation efforts.",
          "Environmentalism",    2,                 "Strong Environmental Regulations",             "Government enforces strict laws to curb pollution and protect ecosystems.",
          "Environmentalism",    3,                 "Balanced Environmental Approach",             "A mix of market incentives and moderate regulations to support sustainability.",
          "Environmentalism",    4,                 "Market-Based Solutions",                      "Government encourages but does not mandate environmental protection.",
          "Environmentalism",    5,                 "Environmental Deregulation",                   "No environmental protections, focusing on unrestricted economic growth."
  )

write.csv(topicstance, file="data/topicstances.csv", row.names=F)
