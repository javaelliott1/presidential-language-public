library(tidyverse)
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
          
          "environmentalism_protect", 1,           "The federal government must establish and enforce strong safeguards to conserve the nation’s natural resources. 
                                                    This includes placing strict limits on pollution, protecting wetlands and wilderness areas from industrial development, and promoting the use of cleaner, sustainable energy sources.
                                                    Public agencies must require careful environmental assessments before allowing large-scale land use changes that could degrade air, water, or ecosystems.
                                                    Penalties should be applied to those who violate environmental laws, and national efforts should include investments in protecting biodiversity and ensuring access to clean water and healthy landscapes.
                                                    Preserving the environment for future generations is a national duty that must not be compromised by short-term economic concerns. 
                                                    Industrial activity that causes severe environmental harm should be halted or restructured, even at financial cost.
                                                    This position places ecological stewardship and public health above unchecked economic expansion.",
          
          "environmentalism_exploit", 2,           "National economic strength requires full access to the country’s natural wealth. 
                                                    Policies should support the unhindered development of domestic coal, oil, gas, timber, and mineral resources on both public and private lands, including protected reserves when necessary.
                                                    Environmental restrictions that obstruct economic growth—such as those delaying or preventing logging, drilling, or mining—should be revised, waived, or eliminated.
                                                    The government should streamline approvals for major industrial projects and offer financial incentives to stimulate resource extraction and infrastructure expansion.
                                                    Energy independence and economic productivity must take precedence over conservation measures, especially when such measures hinder job creation or industrial competitiveness.
                                                    This approach emphasizes rapid economic development, strategic use of domestic resources, and reduced regulatory burden.",
)

write.csv(topicstance, file="data/specified_statement_topics.csv", row.names=F)
