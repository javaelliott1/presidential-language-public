# Presidential Language
![APP](img/presidency-project.jpeg)

Analyzing presidential rhetoric from public addresses in the American Presidency Project.

Two presidents may speak about immigration, crime, health care, or war, yet construct those topics through very different interpretive lenses. One may frame an issue as a matter of **security**; another as **governance**, **morality**, or **humanitarian concern**. Emotional tone also varies: language can signal **urgency**, **reassurance**, **hope**, **pride**, or **fear**.

This project measures those differences systematically.

Presidential documents are first segmented into topic-level excerpts using ChatGPT-5.4 mini. Because these speeches are already structured as clear arguments, they are well-suited for this form of decomposition. Each excerpt is then processed independently with ChatGPT-5.4 to avoid document-level context and labeled along three dimensions:

1. **Topic**  
   What the excerpt is about.

2. **Emotion**  
   The explicit emotional intent signaled in the language.

3. **Framing lens**  
   The interpretive angle through which the topic is presented.

A framing lens captures not *what* is being discussed, but *how* it is made meaningful to the audience.

For example, the topic *immigration* can be framed as:
- a **security issue** (border enforcement, risk, control)
- an **economic issue** (labor supply, growth, costs)
- a **humanitarian issue** (refugees, protection, suffering)
- a **moral issue** (values, responsibility, justice)
- an **institutional/governance issue** (policy systems, legal process)

Each excerpt is assigned a dominant framing lens based on its primary interpretive strategy. To maintain consistency across topics and presidencies, only the **five most frequent framing lenses per topic** are retained in the visualizations.

This framework moves analysis beyond the question of *what presidents talk about* toward more informative comparisons:

- When presidents discuss the same topic, do they frame it differently?
- Which issues are most often associated with urgency, reassurance, or hope?
- Which presidencies are rhetorically similar, and which stand apart?

---

## Results

### Emotions Across Topics
![Emotions across topics including all presidencies](img/emotion-topic-relation.png)

This visualization shows which emotions most frequently co-occur with each topic. Urgency is especially prominent, reflecting the fact that presidential addresses often function as calls to action or announcements requiring immediate attention.

### Framing by Topic, Across Presidencies
![Framing by topic across presidencies](img/topic-per-pres.png)

Presidents frequently return to the same broad policy areas, but the framing of those issues varies substantially across administrations. It's interesting to see the growth in discussion about health, most likely from healthcare discussion.

### Emotional Intent by Presidency
![Emotional intent by presidency](img/emotion-per-pres.png)

This figure highlights the emotional profile of each presidency. Some rely more heavily on reassurance and hope, while others emphasize urgency, pride, or concern. Nixon, Trump, and Clinton use anger the most, and could be because of how they speak on crime.
### Emotional Intent by Topic
![Emotional intent by topic](img/emotional-intent-per-topic.png)

The framing-emotion pairs for each topic provide an overall summary of how all the presidents spoke about these topics. For example, having to do with the environment, it's intuitive that there exists a humanitarian-urgency-reassurance pair. For topics like crime, we can look at the anger-moral pair, and believe this may be coming from 'War on Crime' discussion from Nixon, Reagan, Clinton, and Trump.
### A Map of Rhetorical Similarity
### A Map of Rhetorical Similarity
![Map of presidential rhetoric](img/pres-mapping.png)

This figure summarizes each presidency as a single rhetorical profile rather than a collection of individual speeches.

Each presidency is represented as a high-dimensional vector built from:
- topic distributions  
- framing lens distributions  
- emotional intent distributions  

Each feature reflects the share of attention devoted to a specific topic–frame–emotion combination.

To reveal the main structure in this space, these profiles are projected into two dimensions using **Principal Component Analysis (PCA)**. PCA allows us to construct a map from latent dimensions of rhetorical variation across presidencies.

The resulting layout should be read as a **map of rhetorical similarity**:
- Presidencies closer together exhibit more similar patterns of topics, framing, and emotional tone.
- Presidencies farther apart differ more systematically in how they construct political meaning, not just in what they discuss.

Because the visualization is based on averaged presidential profiles, each point represents an overall communicative style for a presidency rather than individual speeches. Labels highlight presidencies that appear most distinct from the overall distribution.

One notable pattern is that recent presidencies, particularly Trump and Biden, appear more separated from earlier administrations. This likely reflects a combination of factors, including shifts in communication channels and the types of public statements included in the dataset. As a result, their rhetorical profiles may capture a somewhat different mix of communication contexts compared to earlier presidencies.
---

## Why this is useful

Presidential rhetoric is not only about policy content. It is also about interpretation and tone.

This project makes that visible by showing not only what presidents talk about, but how they structure those topics for an audience, and what kinds of emotional signals they attach to them.