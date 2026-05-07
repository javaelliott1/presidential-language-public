# Presidential Language
![APP](img/presidency-project.jpeg)

Analyzing presidential rhetoric from presidential public addresses from the American Presidency Project.

Two presidents may both speak about immigration, crime, health care, or war, but describe those topics through very different lenses. One may frame an issue as a matter of **security**; another may present it as a question of **governance**, **morality**, or **humanitarian concern**. The emotional tone can shift too: language can signal **urgency**, **reassurance**, **hope**, **pride**, or **fear**.

This project is about measuring those differences systematically.

Presidential documents are first segmented into topic excerpts with ChatGPT-5.4 mini. The documents collected are well-suited for this segmentation since speeches like these are crafted in clear arguments. Then ChatGPT-5.4 is run again, separately on each segment to avoid global document context, to label each excerpt with three things:

1. **Topic**  
   What the excerpt is about.

2. **Framing lens**  
   The interpretive angle used to present that topic.

3. **Emotion**  
   The explicit emotional intent signaled in the language.

That lets us move past a simple question like, *“What did this president talk about?”* and toward more interesting ones:

- When presidents discuss the same topic, do they frame it differently?
- Which issues are most often paired with urgency, reassurance, or hope?
- Which presidencies look rhetorically similar, and which stand out?

## Results

### Emotions Across Topics
![Emotions across topics including all presidencies](img/emotion-topic-relation.png)

Which emotions most commonly appear with which topics. Urgency is popular, most likely since in public addresses a president is calling for or announcing something to be done. 

### Framing by topic, across presidencies
![Framing by topic across presidencies](img/topic-per-pres.png)

Presidents often return to the same broad topics, but the framing can differ substantially from one presidency to the next.

### Emotional intent by presidency
![Emotional intent by presidency](img/emotion-per-pres.png)

This figure highlights the emotional profile of each presidency. Some rely more heavily on reassurance or hope, while others lean more into urgency, pride, or sadness.

### Emotional intent by topic
![Emotional intent by topic](img/emotional-intent-per-topic.png)

Some topics tend to carry fairly stable emotional patterns. Others vary much more depending on who is speaking and how the issue is being presented.

### A map of rhetorical similarity
![Map of presidential rhetoric](img/pres-mapping.png)

This figure combines topic, framing, and emotion into a broader rhetorical profile for each presidency. Presidencies that appear close together are more similar in how they speak; those farther apart are more distinct.

## Why this is useful

Presidential rhetoric is not just about policy content. It is also about interpretation and tone.

This project tries to make that visible by showing not only what presidents talk about, but how they structure those topics for an audience, and what kinds of emotional signals they attach to them.

