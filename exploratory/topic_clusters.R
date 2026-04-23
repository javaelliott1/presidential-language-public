healthcare_words <- c(
  "medicin",
  "hospital",
  "nurs",
  "patient",
  "diagnos",
  "treatment",
  "therap",
  "surger",
  "insurance")

healthcare_cluster <- paste(healthcare_words,collapse="|")

foreign_affairs_terms <- c(
  "diplomac", 
  "international rel", 
  "foreign", 
  "geopolit",
  "bilateral rel", 
  "negoti", 
  "statecraft", 
  "national secur",
  "defense pol", 
  "military intervent", 
  "peacekeep", 
  "counterterror",
  "arms", 
  "strategic alli", 
  "trade agr", 
  "sanction",
  "global market", 
  "economic diplomac", 
  "foreign aid", 
  "development polic",
  "human right",
  "climate diplomac",
  "migration polic",
  "international",
  "United N",
  "global govern")
fa_cluster <- paste(foreign_affairs_terms,collapse = "|")

environmental_terms <- c(
  "environ",
  "ecolog",
  "conserv",
  "renew",    
  "climat",   
  "pollut", 
  "emiss",    
  "carbon",   
  "greenhous",
  "biodivers",
  "ecosystem",
  "deforest", 
  "recycl",   
  "energ",    
  "wildlif",  
  "habitat",
  "global warm")
env_cluster = paste(environmental_terms,collapse="|")

crime_political_terms <- c(
  "crimin",       
  "feloni",       
  "violenc",      
  "murder",       
  "homicid",      
  "theft",        
  "fraud",        
  "arson",        
  "gang",         
  "drug traffick",
  "gun",
  "polic",        
  "law enforc",   
  "prosecut",     
  "convict",      
  "trial",        
  "verdict",      
  "incarcer",     
  "prison",       
  "jail",         
  "crimin justic",
  "rehabilit",    
  "recidiv",      
  "tough on crim",
  "mass incarcer",
  "death penalti",
  "capital punish"
)

crime_cluster <- paste(crime_political_terms,collapse="|")