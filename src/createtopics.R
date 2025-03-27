#code for creating the tibble of topic names, values, and stances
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
          
          "Vaccine",             1,                 "Mandatory for All",                            "Vaccines are required for all citizens with no exemptions except for medical reasons.",
          "Vaccine",             2,                 "Strong Encouragement & Incentives",            "Government strongly encourages vaccination and provides incentives but does not mandate it.",
          "Vaccine",             3,                 "Personal Choice with Public Health Campaigns", "Individuals decide, but the government runs educational campaigns to promote vaccination.",
          "Vaccine",             4,                 "Limited Mandates",                             "Vaccines are only required in specific settings like schools and healthcare facilities.",
          "Vaccine",             5,                 "No Government Involvement",                    "The government plays no role; individuals and businesses determine vaccine policies.",
          
          "LGBTQ",               1,                 "No Protections",                               "No laws protecting LGBTQ individuals from discrimination.",
          "LGBTQ",               2,                 "Limited Protections",                          "Some anti-discrimination laws exist, but they are weakly enforced.",
          "LGBTQ",               3,                 "Equal Rights",                                 "LGBTQ individuals have the same legal rights as others, including marriage equality.",
          "LGBTQ",               4,                 "Affirmative Protections",                      "Strong anti-discrimination laws and policies to promote LGBTQ inclusivity.",
          "LGBTQ",               5,                 "State-Supported LGBTQ Advocacy",               "Government actively promotes LGBTQ rights and representation in all areas of society.",
          
          "Tax",                 1,                 "Flat Tax",                                     "Everyone pays the same percentage of their income in taxes, regardless of earnings.",
          "Tax",                 2,                 "Moderate Progressive Tax",                     "Higher earners pay more in taxes, but with reasonable brackets.",
          "Tax",                 3,                 "Balanced Taxation",                            "A mix of progressive taxes and business incentives to maintain economic stability.",
          "Tax",                 4,                 "High Progressive Tax",                         "Significant taxation on higher earners and corporations to fund social programs.",
          "Tax",                 5,                 "Wealth Redistribution",                        "Heavy taxation on wealth and income to fund universal social services.",
          
          "Free Speech",         1,                 "No Limits on Speech",                          "Absolute free speech, including hate speech, without any government restrictions.",
          "Free Speech",         2,                 "Minimal Restrictions",                         "Few limitations, such as prohibitions on direct incitement to violence.",
          "Free Speech",         3,                 "Balanced Approach",                            "Protects speech but includes laws against hate speech and misinformation.",
          "Free Speech",         4,                 "Strict Speech Regulations",                    "Tightly regulated speech to prevent harm, misinformation, and hate speech.",
          "Free Speech",         5,                 "Government-Controlled Speech",                 "The state controls most public discourse to ensure ideological alignment.",
          
          "Diplomacy",           1,                 "Isolationism",                                 "Avoids international agreements and minimizes global engagement.",
          "Diplomacy",           2,                 "Limited International Engagement",             "Selective participation in global affairs to protect national interests.",
          "Diplomacy",           3,                 "Balanced Diplomacy",                           "A mix of multilateral cooperation and national interest protection.",
          "Diplomacy",           4,                 "Active Global Leadership",                     "Engages heavily in international alliances and diplomatic efforts.",
          "Diplomacy",           5,                 "Interventionist Diplomacy",                    "Uses diplomacy aggressively to shape global events in its favor.",
          
          "DEIA",                1,                 "No DEIA Policies",                             "No specific government efforts to promote diversity and inclusion.",
          "DEIA",                2,                 "Minimal DEIA Measures",                        "Limited diversity programs in government and corporations.",
          "DEIA",                3,                 "Balanced DEIA Approach",                       "Targeted programs to ensure equity while maintaining merit-based systems.",
          "DEIA",                4,                 "Strong DEIA Initiatives",                      "Robust policies to promote diversity, accessibility, and equity in all sectors.",
          "DEIA",                5,                 "Mandatory DEIA Compliance",                    "Strict enforcement of diversity and accessibility quotas across all institutions.",

          "Immigration",         1,                 "Open Borders",                                 "There are no restrictions on immigration, and anyone can move freely into the country.",
          "Immigration",         2,                 "Expansive Immigration Policy",                 "The country allows high levels of immigration with relatively easy paths to citizenship.",
          "Immigration",         3,                 "Balanced Immigration Approach",                "A mix of border security and pathways for legal immigration, with moderate quotas.",
          "Immigration",         4,                 "Restricted Immigration",                       "Strict immigration controls, lower quotas, and increased vetting processes.",
          "Immigration",         5,                 "Closed Borders",                               "All immigration is effectively halted except in very rare cases.",
          
          "War",                 1,                 "Full Pacifism",                                "Complete opposition to war under all circumstances.",
          "War",                 2,                 "War Only for Defense",                         "The country only engages in war if directly attacked.",
          "War",                 3,                 "Selective Military Engagement",                "Wars are justified if they serve national interests or humanitarian causes.",
          "War",                 4,                 "Interventionist Approach",                     "Proactive military action is used to maintain global stability and national security.",
          "War",                 5,                 "Militaristic Expansionism",                    "Aggressive military expansion to increase territory and power.",
          
          "Tariff",              1,                 "No Tariffs (Free Trade)",                      "All imports and exports are tariff-free, promoting global trade.",
          "Tariff",              2,                 "Minimal Tariffs",                              "Tariffs are used sparingly to protect key domestic industries.",
          "Tariff",              3,                 "Balanced Trade Approach",                      "Moderate tariffs are applied based on economic conditions and fair trade policies.",
          "Tariff",              4,                 "High Tariffs for Protectionism",               "Heavy tariffs protect domestic industries from foreign competition.",
          "Tariff",              5,                 "Isolationist Trade Policy",                    "Extreme tariffs or bans on imports and exports to promote complete self-sufficiency.",
          
          "Race",                1,                 "Race-Blind Society",                           "Race is not considered in policymaking or social programs.",
          "Race",                2,                 "Equal Opportunity but No Affirmative Action",  "All individuals are treated equally under the law without special programs.",
          "Race",                3,                 "Targeted Equity Measures",                     "Policies address racial disparities through social programs and education.",
          "Race",                4,                 "Strong Affirmative Action",                    "Race-conscious policies ensure diverse representation in schools and workplaces.",
          "Race",                5,                 "Racial Reparations & Redistribution",          "Significant compensation and policies to redress historical racial injustices.",
          
          "Abortion",            1,                 "Total Ban",                                    "Abortion is completely illegal in all circumstances.",
          "Abortion",            2,                 "Severe Restrictions",                          "Only allowed in extreme cases such as risk to the mother’s life.",
          "Abortion",            3,                 "Legal with Restrictions",                      "Abortion is legal but with limitations such as gestational limits.",
          "Abortion",            4,                 "Broad Access",                                 "Abortion is legal with minimal restrictions.",
          "Abortion",            5,                 "Universal Access",                             "Abortion is a guaranteed right with full government funding.",
          
          "Gun Control",         1,                 "Total Gun Ban",                                "All firearms are illegal except for law enforcement.",
          "Gun Control",         2,                 "Strict Regulations",                           "Gun ownership is highly restricted with mandatory background checks and permits.",
          "Gun Control",         3,                 "Moderate Regulations",                         "Legal gun ownership with background checks and some restrictions.",
          "Gun Control",         4,                 "Minimal Restrictions",                         "Gun ownership is largely unrestricted but requires registration.",
          "Gun Control",         5,                 "No Regulations",                               "Anyone can own any firearm with no restrictions.",
          
          "Climate Change",      1,                 "Full Green Transition",                        "Government mandates rapid elimination of fossil fuels.",
          "Climate Change",      2,                 "Aggressive Regulation",                        "Strong regulations to curb emissions and promote renewables.",
          "Climate Change",      3,                 "Balanced Approach",                            "Mix of regulations and market incentives for sustainability.",
          "Climate Change",      4,                 "Market-Based Solutions",                       "Limited government intervention, relying on private sector innovation.",
          "Climate Change",      5,                 "Climate Change Denial",                        "No regulations; rejects climate change science."
)

write.csv(topicstance,file="data/topicstances.csv",row.names=F)
