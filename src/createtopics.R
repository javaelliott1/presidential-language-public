library(tidyverse)

topicstance <-
  tribble(~topic_name,           ~value,            ~stance,                                        ~describe,
          "Healthcare",          1,                 "Full State Control",                           "The government owns and operates all healthcare facilities, and all services are fully funded and administered by the state.",
          "Healthcare",          2,                 "Single-Payer Universal Healthcare",            "A publicly funded system where the government provides healthcare to all citizens, but private providers may still operate.",
          "Healthcare",          3,                 "Mixed Public-Private System",                  "A blend of government-funded and private healthcare options, allowing individuals to choose between them.",
          "Healthcare",          4,                 "Privatized with Safety Net",                   "Mostly private healthcare with limited government support for low-income individuals.",
          "Healthcare",          5,                 "Pure Free Market",                             "No government involvement; all healthcare services are provided by private entities, with pricing dictated by supply and demand.",
          
          "Unions",              5,                 "Ban on Labor Unions",                          "All labor unions are illegal, and collective bargaining is prohibited.",
          "Unions",              4,                 "Severely Restricted Union Rights",             "Unions exist but face heavy legal restrictions on strikes and bargaining.",
          "Unions",              3,                 "Balanced Union and Employer Rights",           "Unions and businesses have equal bargaining power, with laws ensuring fair negotiations.",
          "Unions",              2,                 "Strong Union Rights",                          "Unions have extensive bargaining power, and laws protect workers' ability to organize.",
          "Unions",              1,                 "Syndicalism",                                  "Worker collectives control industries, and all economic decisions are made through unionized labor structures.",

          "Vaccine",             1,                 "Mandatory for All",                            "Vaccines are required for all citizens with no exemptions except for medical reasons.",
          "Vaccine",             2,                 "Strong Encouragement & Incentives",            "Government strongly encourages vaccination and provides incentives but does not mandate it.",
          "Vaccine",             3,                 "Personal Choice with Public Health Campaigns", "Individuals decide, but the government runs educational campaigns to promote vaccination.",
          "Vaccine",             4,                 "Limited Mandates",                             "Vaccines are only required in specific settings like schools and healthcare facilities.",
          "Vaccine",             5,                 "No Government Involvement",                    "The government plays no role; individuals and businesses determine vaccine policies.",
          
          "LGBTQ",               5,                 "Criminalization of LGBTQ Identities",          "LGBTQ identities are illegal, with criminal penalties for same-sex relationships and gender nonconformity.",
          "LGBTQ",               4,                 "No Legal Protections",                         "LGBTQ people face legal discrimination with no recourse.",
          "LGBTQ",               3,                 "Don't Ask, Don't Tell",                        "LGBTQ individuals can exist quietly but face restrictions on expression and recognition.",
          "LGBTQ",               2,                 "Equal Rights",                                 "LGBTQ individuals have the same legal rights as others, including marriage equality.",
          "LGBTQ",               1,                 "State-Supported LGBTQ Advocacy",               "Government actively promotes LGBTQ rights and representation in all areas of society.",
          
          "Taxation Levels",     5,                 "Minimal Taxation",                             "Government collects only the bare minimum to maintain basic functions.",
          "Taxation Levels",     4,                 "Low Taxes",                                    "Tax rates are generally low, with few government-funded services.",
          "Taxation Levels",     3,                 "Moderate Taxation",                            "A balance between taxes and government services.",
          "Taxation Levels",     2,                 "High Taxation",                                "Higher taxes fund extensive government programs.",
          "Taxation Levels",     1,                 "Maximum Taxation",                             "Very high tax rates to support a large welfare state.",
            
          "Tax Distribution",    5,                 "Regressive Tax System",                        "Taxes disproportionately burden lower-income individuals.",
          "Tax Distribution",    4,                 "Flat Tax",                                     "Everyone pays the same percentage of income in taxes.",
          "Tax Distribution",    3,                 "Moderate Progressive Tax",                     "Higher earners pay more in taxes, but with reasonable brackets.",
          "Tax Distribution",    2,                 "High Progressive Tax",                         "Significant taxation on higher earners and corporations to fund social programs.",
          "Tax Distribution",    1,                 "Wealth Redistribution",                        "Heavy taxation on wealth and income to fund universal social services.",
          
          "Diplomacy",           5,                 "Isolationism",                                 "Avoids international agreements and minimizes global engagement.",
          "Diplomacy",           4,                 "Limited International Engagement",             "Selecti ve participation in global affairs to protect national interests.",
          "Diplomacy",           3,                 "Balanced Diplomacy",                           "A mix of multilateral cooperation and national interest protection.",
          "Diplomacy",           2,                 "Active Global Leadership",                     "Engages heavily in international alliances and diplomatic efforts.",
          "Diplomacy",           1,                 "Interventionist Diplomacy",                    "Uses diplomacy aggressively to shape global events in its favor.",
          
          "DEIA",                5,                 "No DEIA Policies",                             "No specific government efforts to promote diversity and inclusion.",
          "DEIA",                4,                 "Minimal DEIA Measures",                        "Limited diversity programs in government and corporations.",
          "DEIA",                3,                 "Balanced DEIA Approach",                       "Targeted programs to ensure equity while maintaining merit-based systems.",
          "DEIA",                2,                 "Strong DEIA Initiatives",                      "Robust policies to promote diversity, accessibility, and equity in all sectors.",
          "DEIA",                1,                 "Mandatory DEIA Compliance",                    "Strict enforcement of diversity and accessibility quotas across all institutions.",
          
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
  
          "Free Speech",         1,                 "No Limits on Speech",                          "Absolute free speech, including hate speech, without any government restrictions.",
          "Free Speech",         2,                 "Minimal Restrictions",                         "Few limitations, such as prohibitions on direct incitement to violence.",
          "Free Speech",         3,                 "Balanced Approach",                            "Protects speech but includes laws against hate speech and misinformation.",
          "Free Speech",         4,                 "Strict Speech Regulations",                    "Tightly regulated speech to prevent harm, misinformation, and hate speech.",
          "Free Speech",         5,                 "Government-Controlled Speech",                 "The state controls most public discourse to ensure ideological alignment.",
          
          "Race",                5,                 "Institutional Discrimination",                 "Explicitly anti-minority policies that enforce segregation or exclusion.",
          "Race",                4,                 "Colorblind Approach",                          "Race is ignored in policymaking, even when disparities exist.",
          "Race",                3,                 "Equal Opportunity but No Affirmative Action",  "All individuals are treated equally under the law without special programs.",
          "Race",                2,                 "Targeted Equity Measures",                     "Policies address racial disparities through social programs and education.",
          "Race",                1,                 "Racial Reparations & Redistribution",          "Significant compensation and policies to redress historical racial injustices.",
          
          "Abortion",            5,                 "Total Ban",                                    "Abortion is completely illegal in all circumstances.",
          "Abortion",            4,                 "Severe Restrictions",                          "Only allowed in extreme cases such as risk to the mother’s life.",
          "Abortion",            3,                 "Legal with Restrictions",                      "Abortion is legal but with limitations such as gestational limits.",
          "Abortion",            2,                 "Broad Access",                                 "Abortion is legal with minimal restrictions.",
          "Abortion",            1,                 "Universal Access",                             "Abortion is a guaranteed right with full government funding.",
          
          "Gun Control",         5,                 "Total Gun Ban",                                "All firearms are illegal except for law enforcement.",
          "Gun Control",         4,                 "Strict Regulations",                           "Gun ownership is highly restricted with mandatory background checks and permits.",
          "Gun Control",         3,                 "Moderate Regulations",                         "Legal gun ownership with background checks and some restrictions.",
          "Gun Control",         2,                 "Minimal Restrictions",                         "Gun ownership is largely unrestricted but requires registration.",
          "Gun Control",         1,                 "No Regulations",                               "Anyone can own any firearm with no restrictions.",
          
          "Environmentalism",    1,                 "Radical Environmentalism",                     "Rapid elimination of fossil fuels, strict regulations, and state-led conservation efforts.",
          "Environmentalism",    2,                 "Strong Environmental Regulations",             "Government enforces strict laws to curb pollution and protect ecosystems.",
          "Environmentalism",    3,                 "Balanced Environmental Approach",              "A mix of market incentives and moderate regulations to support sustainability.",
          "Environmentalism",    4,                 "Market-Based Solutions",                       "Government encourages but does not mandate environmental protection.",
          "Environmentalism",    5,                 "Environmental Deregulation",                   "No environmental protections, focusing on unrestricted economic growth.",
          
          "Individualism",       1,                 "Communal Collectivism",                        "Society prioritizes collective well-being; strong social safety nets and shared responsibility.",
          "Individualism",       2,                 "Community-Oriented",                           "Emphasis on mutual support and civic duty with some individual freedoms.",
          "Individualism",       3,                 "Balanced Autonomy",                            "A balance between individual rights and communal obligations.",
          "Individualism",       4,                 "Individual-Centered",                          "Individual rights and personal freedom are emphasized over collective needs.",
          "Individualism",       5,                 "Radical Individualism",                        "Absolute prioritization of personal liberty and self-reliance, minimal to no collective responsibility.",
          
          "Partisanship",        5,                 "Hardline Partisanship",                        "Total loyalty to one political party; rejection of compromise.",
          "Partisanship",        4,                 "Partisan Lean",                                "Strong ideological lean with occasional openness to opposition views.",
          "Partisanship",        3,                 "Ideologically Mixed",                          "Holds views across the political spectrum; not aligned with any party.",
          "Partisanship",        2,                 "Nonpartisanship",                              "Values political neutrality; votes based on issues, not party.",
          "Partisanship",        1,                 "Anti-Partisan Disengagement",                  "Deliberate rejection of the party system and often the political process itself; may include political apathy, distrust, or total disengagement.",
          
          "Govt Involvement",    1,                 "State-Led Governance",                         "Strong government control across most sectors of life and economy.",
          "Govt Involvement",    2,                 "Active Government Role",                       "Government plays a major role in regulation, welfare, and public services.",
          "Govt Involvement",    3,                 "Mixed Governance",                             "Balanced public-private responsibilities; moderate government role.",
          "Govt Involvement",    4,                 "Limited Government",                           "Minimal state intervention; preference for private sector solutions.",
          "Govt Involvement",    5,                 "Minimalist/Libertarian Governance",            "Government is restricted to protecting private property, enforcing contracts, and maintaining public order; all other services are privatized."
  )

topicstance <-
  tribble(~topic_name,         ~stance_index, ~stance,
          "healthcare",        1,             "There ought to be a public option or government-funded coverage provided.",
          "healthcare",        2,             "There ought to be government assistance with insurance costs.",
          "healthcare",        3,             "Only private entities should provide healthcare services.",
                                        
          "environmentalism",  1,             "The environment needs to be protection via federal regulation.",
          "environmentalism",  2,             "Our natural resources should be tapped for economic growth."
  )

#public option/ govt coverage provided (against -5 to 5 pro )
#govt assistance w/ insurance costs (against -5 to 5 pro)
#all healthcare services are provided by private entities (against -5 to 5 pro)
#the environment needs protection via federal regulation
#our natural resources should be tapped for economic growth

write.csv(topicstance, file="data/topicstances.csv", row.names=F)

