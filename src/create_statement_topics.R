library(tidyverse)

topicstance <-
  tribble(~topic_name,         ~stance_index, ~stance,
          # "healthcare",        1,             "The government should provide universal healthcare to all citizens.",
          # "healthcare",        2,             "The government should only assist in healthcare costs.",
          # "healthcare",        3,             "Only private entities should provide healthcare services.",
          # 
          # "environmentalism",  1,             "The environment needs to be protection via federal regulation.",
          # "environmentalism",  2,             "Our natural resources should be tapped for economic growth.",
          
          
  )


write.csv(topicstance, file="data/statementtopics.csv", row.names=F)


library(tibble)

library(tibble)

topicstance <- 
  tribble(~topic_name,                ~stance_index, ~stance,
          "healthcare_universal",     1,           "The government must finance and administer a single-payer healthcare system that provides medically necessary services—
                                                    including doctor visits, hospital care, prescription drugs, and preventive screenings—free at the point of use for all legal residents.
                                                    Coverage must be universal, mandatory, and publicly funded through progressive taxation.
                                                    No private health insurance should be permitted to cover services included in the public plan.
                                                    Administrative authority is centralized under a federal health agency that sets reimbursement rates and treatment guidelines.
                                                    This system eliminates out-of-pocket payments for in-network services and guarantees coverage regardless of employment or income.
                                                    It prioritizes government-led economic redistribution and full regulatory control over the healthcare sector.",
          
          "healthcare_assist",        2,           "The government should provide direct financial assistance to cover healthcare premiums and out-of-pocket costs only for individuals below 200% of the federal poverty level, the elderly (65+), and people with qualifying disabilities.
                                                    Healthcare services themselves should remain privately delivered through a competitive insurance market.
                                                    Federal intervention is limited to providing tax credits, subsidies through state or federal marketplaces, and regulation of premium rates and pre-existing condition clauses.
                                                    The government does not set prices for procedures or medications but monitors for anticompetitive practices.
                                                    This policy supports limited redistribution to specific groups while preserving market-based service provision.
                                                    It reflects a constrained, targeted use of public funds in an otherwise private healthcare economy.",
          
          "healthcare_private",       3,           "All healthcare services—including insurance, hospital care, and pharmaceuticals—should be provided and financed solely by private entities, with no government subsidies, mandates, or ownership.
                                                    Individuals must purchase their own insurance or pay out-of-pocket for care.
                                                    The government’s role is limited to enforcing private contracts and basic fraud protections; it may not regulate pricing or access.
                                                    Emergency care is not guaranteed and is treated as a service like any other commercial product.
                                                    This position assumes all medical decisions and financial risks are the responsibility of the consumer.
                                                    It reflects maximal economic freedom and full rejection of public responsibility in healthcare.",
          
          "environmentalism_protect", 1,           "The federal government must impose and enforce environmental regulations to cap carbon dioxide emissions at no more than 350 ppm, prohibit the destruction of protected wetlands, and mandate renewable energy targets for all states.
                                                    Agencies like the EPA should require impact assessments before any industrial land-use change.
                                                    These rules must include fines for noncompliance, a national carbon pricing mechanism, and federal investment in biodiversity conservation projects.
                                                    Conservation of clean drinking water, air quality, and wildlife corridors must be enforced with federal oversight.
                                                    Industrial projects violating these protections are to be shut down or restructured regardless of economic impact.
                                                    This position prioritizes ecological sustainability and regulatory intervention over short-term economic expansion.",
          
          "environmentalism_exploit", 2,           "Economic development policy should allow for unrestricted domestic extraction of coal, petroleum, natural gas, timber, and rare-earth minerals on public and private lands, including national reserves and offshore zones.
                                                    Environmental regulations, such as the Clean Water Act and Endangered Species Act, should be suspended when they impede drilling, logging, or mining operations.
                                                    Federal permits should be fast-tracked for large-scale industrial infrastructure, including pipelines and refineries.
                                                    Conservation objectives should not interfere with strategic energy independence or GDP growth.
                                                    The government should incentivize domestic production through tax credits, lease auctions, and infrastructure subsidies.
                                                    This approach prioritizes short-term national economic output",
)

write.csv(topicstance, file="data/specified_statement_topics.csv", row.names=F)
