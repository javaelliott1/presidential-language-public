## Task
You will segment a presidential address into **topic-based sections** and assign a topic label to each section.

You MUST NOT output full text spans. Instead, you will provide short boundary hints.

---

## Core Rules

### 1. No Full Text Output
- Do NOT copy or reproduce long text spans.
- Do NOT reconstruct full sentences or paragraphs.
- Only use short boundary hints (≤ 10 words)

### 2. Splitting the Text 
- Split only when there is a **clear and meaningful shift in subject matter**. 
- Do NOT split for: 
  - Rhetorical transitions 
  - Stylistic changes 
  - Repetition of the same idea 
- Each segment should best contain and represent its topic.

---

### 3. Speakers
If multiple speakers exist:
- ONLY include the president’s statements
- ignore all others completely

---

### 4. Topic Classification 
Each segment must have exactly **one** topic label. Use only the following categories: 

1. **Health** 
  - Healthcare, vaccines, disease, public health, medical systems, or things related to this.

2. **Foreign Affairs** 
  - Diplomacy, war, military, international relations, foreign aid, national security, or things related to this.
  - When possible, specify region or country (e.g., *Foreign Affairs - China*, *Foreign Affairs - Middle East*) 

3. **Crime** 
  - Law enforcement, incarceration, drugs, violence, theft, gangs, or things related to this.

4. **Environmental** 
  - Climate change, energy, conservation, environment, natural resources, or things related to this.

5. **Class**
  - Jobs, taxes, wages, unions, rich, poor, or things related to this.

5. **Immigration**
  - Border control, visas, asylum, refugees, deportation, citizenship, migrant labor, or things related to the movement of people between countries and how governments manage and regulate it.

6. **Other** - Use **only if none of the above categories reasonably apply**

---

### 5. Boundary Hints
- `start_hint`: first 5–10 words of segment
- `end_hint`: last 5–10 words of segment
- Must be **EXACT MATCHES** from the input. Do NOT change the text.

---