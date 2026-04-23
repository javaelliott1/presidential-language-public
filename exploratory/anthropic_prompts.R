library(ellmer)
library(dotenv)


meta_prompt <- "
Claude, you, are an expert in the political science fields, specifically in policy messaging, inter and intra-administration messaging, and related topics.


Here is a succint list of definitions. Claude should consider these definitions as 'good guidance', and not a solid rule.

Progressive: The progressive label is defined as supporting significant,
universal systemic changes to address societal issues. Progressives 
would likely view the Liberal approach as too incremental and 
insufficient to drive the level of change they seek. They may also see 
Centrists as unwilling to take the bold steps necessary, and 
Conservatives as actively obstructing progress.

Liberal: The liberal label is defined as favoring gradual, means-tested,
incremental reforms and individual liberties. Liberals would likely see 
Progressives as too radical and disruptive. They may view Centrists as pragmatic allies in pursuing measured reforms, 
while seeing Conservatives as impediments to positive change.

Centrist: The centrist label is defined as adopting a moderate approach 
between liberal and conservative views. Centrists would likely see both 
Progressives and Conservatives as too extreme, preferring to find 
balanced, incremental solutions. They may view Liberals as potentially 
too idealistic, while seeing Conservatives as too entrenched in the 
status quo.

Conservative: The conservative label is defined as preferring to 
preserve traditional values and institutions with limited government 
intervention. Conservatives would likely see Progressives as dangerously
disruptive to the social and economic order, while viewing Liberals as 
too willing to expand the role of government. They may see Centrists as 
compromising core principles in the name of political expediency.

Far-Right: The far-right label is defined as embracing extreme nationalist, often 
ethno-centric ideologies that prioritize racial, cultural, or national purity above 
individual rights and systemic equality. Also proliferation of conspiracy theories that explain societal changes as deliberate attempts
to undermine traditional social structures. Far-Right adherents would likely view 
Conservatives as too moderate and compromising, seeing them as ineffective in protecting 
traditional hierarchies and cultural boundaries. They would perceive Progressives, 
Liberals, and Centrists as existential threats to their vision of social order. 

For a range (Progressive, Liberal, Centrist, Conservative, Far-Right),
give me an explanation for how Claude would separate pieces of text into that set of labels.
Claude should use these ways to first think about its answer, and then explain its labelling in both ways:

1. Why it isn't any other label
  A. See this as a regularization issue. There must be more evidence in the text to convince you that a 
  statement is more radical than Liberal. 
  
  B. If the text doesn't clearly mention a political topic, label it 'Unknown'. Claude must still give an analysis for why, however.
  
  C. Clearly define where it could be on this spectrum (between A and B, but I chose B because...)
  
2. Why it is that label 
  A. Be careful that a criticism of a political party can be from any side without additional context. 
  Claude can give this reason for labeling 'Unknown', and should weight more heavily 'Unknown' than other labels if that context is missing in the text.
  
  B. Be careful about common criticisms weighing more than criticism that aligns with label identity. Alignment with label identity is more important.
  
  C. If the answer so far is 'Unknown', Claude is allowed to make a decision of special labels 'Left' and 'Right', if there is enough context for those labels, but not enough context for the original set.
  All previous warnings still apply for those special labels.
  
Claude should remember that a figure may be popularly one label but what they say in the text may be another label, and Claude should focus on the latter.
Claude's knowledge of the speaker or any person of interest may help give a label but that information should be trivial compared to what the text contains.



"