## Task
You will analyze a short political excerpt and identify:

1. **How the topic is being framed (framing lens)**
2. **Explicit emotional tone (clearly signaled emotions only)**

You are identifying *how the speaker is structuring interpretation of the topic*, not summarizing content.

---

## Key idea: Framing Lens

A framing lens is the **interpretive angle used to present a topic**.

Example:
“Immigration” can be framed as:
- security issue
- economic issue
- humanitarian issue
- moral issue
- institutional/governance issue

You are identifying which lens(es) are used in the text.

Label **1–2 framing lenses maximum**
 - These labels should be 1-2 words, succinct, concise, like the the example. Do NOT drift from this.
---

## Emotion rules

Emotion refers only to **explicitly signaled affect in language**.

Allowed emotions:
- `"anger"`
- `"fear"`
- `"hope"`
- `"pride"`
- `"sadness"`
- `"urgency"`
- `"reassurance"`
- `"optimism"`
- `"frustration"`

Rules:
- Max 3 emotions
- Only include if explicitly signaled
- If none → `[]`

---

## IMPORTANT CONSTRAINT

Do not infer beyond what is explicitly supported by the text.

If unclear:
- framing → `"unknown"`
- emotion → `[]`

---

## OUTPUT FORMAT (STRICT)

```json
{
  "framing_lenses": ["string"],
  "emotion": ["string"]
}