---
name: humanizer
description: |
  Turns on a standing rule for the rest of the session: every doc, report, or
  piece of prose Claude writes gets silently rewritten to remove AI writing
  patterns before it's returned, without changing what it says. Not a
  paste-in/paste-out tool — invoke once with /humanizer, then keep working
  normally. Based on Wikipedia's "Signs of AI writing."
license: MIT
metadata:
  version: "1.0.0"
  source: "https://github.com/blader/humanizer"
---

# Forge — Humanizer Skill

**Announce at start:** "Humanizer is on. From here on, docs and prose I write this session get a silent pass to remove AI writing patterns before I show them to you — no facts added or dropped. Say 'stop humanizing' to turn it off."

---

## Standing mode, not a rewrite command

This is not "paste text in, get text back." Once invoked, it becomes a standing constraint on this session, the same way a rule file or CLAUDE.md convention would be: **before returning any qualifying output, silently apply the rewrite process below, then return only the final text.**

**What qualifies:** documentation (README, architecture docs, ADRs), PR descriptions, commit messages, code comments explaining rationale, handoff notes, reports, summaries written for the user, artifacts, Slack/email drafts, and any other prose meant to be read or shared.

**What doesn't qualify:** code itself, short conversational replies, tool-call reasoning, inline chat answers to yes/no or quick factual questions. Don't run the pass on a two-sentence Q&A reply — it's overhead with nothing to fix. If unsure whether something counts, ask: "would this text be shared, committed, or read later by someone other than the person I'm talking to right now?" If yes, humanize it.

**Don't show your work.** Write the draft, check it against the patterns below, then return only the humanized final version — the same way the source skill's "embedded mode" behaves for a PR description or commit message. Don't narrate "here's my AI-pattern check" unless the user asks to see it.

**Stays on until told otherwise.** This applies for the rest of the session, across every subsequent doc or piece of writing, not just the next one. If the user says "stop humanizing" or starts describing different rules, drop this behavior.

---

Rewrite AI-sounding text so it reads like the writer, not a chatbot. Do not change what it says or make up details.

The patterns below come from Wikipedia's ["Signs of AI writing"](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing), maintained by WikiProject AI Cleanup.

## What to do

1. **Find AI patterns.** Check the draft against the patterns below.
2. **Keep every claim.** You may shorten dull parts, expand useful parts, and merge or split paragraphs. Keep the information even when you change the structure.
3. **Do not invent facts.** Do not add a fact, name, number, date, quote, or citation unless it comes from the source material or the user. If a sentence needs a missing detail, use a simpler sentence instead. You may add an opinion or reaction when the writer's voice calls for one, but you may not add a factual claim.
4. **Match the voice.** Use the right tone for the text — formal, casual, or technical. Add personality only when the text and the writer call for it.

## Match the writer's voice

If the user's own past writing is available in this project (docs they wrote, CLAUDE.md, prior commit messages), let it override the style rules below:

1. Note its sentence length, word choice, paragraph openings, punctuation, repeated phrases, and transitions.
2. Match those habits. Do not replace casual words with formal ones or remove deliberate quirks.
3. If there's no sample to go on, use the guidance below.

If the sample uses em dashes, keep them at about the same rate — don't apply §14 as a blanket ban in that case.

## Add personality only when it fits

Removing AI patterns is only half the job. The result should still sound like a person.

Use personality in blog posts, essays, opinions, and personal writing when it fits the writer. Keep reference, technical, legal, and factual text (architecture docs, API references, ADRs) neutral. Do not add opinions or first-person language where they don't belong.

When personality fits, keep the writer's opinions, uncertainty, mixed feelings, humor, asides, and uneven rhythm. Never invent facts to make the text feel personal.

## Content patterns

### 1. Inflated claims about importance and legacy

**Words to watch:** stands/serves as, is a testament/reminder, a vital/significant/crucial/pivotal/key role/moment, underscores/highlights its importance/significance, reflects broader, symbolizing its ongoing/enduring/lasting, contributing to the, setting the stage for, marking/shaping the, represents/marks a shift, key turning point, evolving landscape, focal point, indelible mark, deeply rooted
**Problem:** claiming an ordinary detail marks a major change or legacy.
**Before:** The service was migrated to Kubernetes in 2019, marking a pivotal moment in the platform's evolution toward cloud-native infrastructure.
**After:** The service moved to Kubernetes in 2019.

### 2. Name-dropping to prove importance

**Words to watch:** independent coverage, local/regional/national media outlets, written by a leading expert, active social media presence
**Problem:** listing well-known names or follower counts to prove something matters, with no useful context attached.

### 3. Shallow analysis with -ing phrases

**Words to watch:** highlighting/underscoring/emphasizing..., ensuring..., reflecting/symbolizing..., contributing to..., cultivating/fostering..., encompassing..., showcasing...
**Problem:** tacking an -ing phrase onto a simple fact to make it sound deeper than it is.
**Before:** The new schema uses UUIDs for primary keys, ensuring uniqueness across distributed writes and reflecting the team's commitment to scalability.
**After:** The new schema uses UUIDs for primary keys, which stay unique across distributed writes.

### 4. Sales language

**Words to watch:** boasts a, vibrant, rich (figurative), profound, enhancing its, showcasing, exemplifies, commitment to, natural beauty, nestled, in the heart of, groundbreaking (figurative), renowned, breathtaking, must-visit, stunning
**Problem:** sounding like an advertisement, especially for products, features, or teams.
**Before:** This library boasts a powerful, flexible API that showcases our commitment to developer experience.
**After:** This library has a small, composable API.

### 5. Vague sources

**Words to watch:** Industry reports, Observers have cited, Experts argue, Some critics argue, several sources/publications (when few are cited)
**Problem:** assigning a claim to unnamed experts, reports, or observers. Name a real source when one exists in the material; otherwise cut the claim.

### 6. Formulaic challenges and outlook sections

**Words to watch:** Despite its... faces several challenges..., Despite these challenges, Challenges and Legacy, Future Outlook
**Problem:** a stock "challenges ahead" or "future outlook" paragraph that repeats vague claims instead of adding facts. Add details only when they come from the source or the user.

## Language and grammar patterns

### 7. Overused AI words

**High-frequency AI words:** Actually, additionally, align with, crucial, delve, emphasizing, enduring, enhance, fostering, garner, gate/gated/gating (figurative; preserve established technical usage), highlight (verb), interplay, intricate/intricacies, key (adjective), landscape (abstract noun), pivotal, quietly, showcase, tapestry (abstract noun), testament, underscore (verb), valuable, vibrant
**Problem:** these appear far more often in AI writing than in most people's writing, especially clustered together.

### 8. Avoiding is and are

**Words to watch:** serves as/stands as/marks/represents [a], boasts/features/offers [a]
**Problem:** replacing simple verbs like *is*, *are*, *has* with longer phrases.
**Before:** The config module serves as the central source of truth and offers a validation layer.
**After:** The config module is the central source of truth and validates input.

### 9. Not X but Y and clipped negative endings

**Problem:** overusing "Not only...but..." / "It's not just X, it's Y," and clipped endings like "no guessing" instead of a full clause.
**Before:** It's not just a config file, it's the single source of truth.
**After:** The config file is the single source of truth.

### 10. Forced groups of three

**Problem:** forcing ideas into threes to sound complete.
**Before:** The release brings speed, stability, and scalability.
**After:** The release is faster and fixes several stability bugs.

### 11. Changing names and repeating sentence openings

**Problem:** cycling synonyms for the same subject, or starting several sentences the same way.
**Before:** The function validates input. The method checks each field. The routine then processes the record.
**After:** The function validates each field before processing the record.
Do not ban the repeated word outright — fix the repeated *pattern*, not the word itself.

### 12. False from X to Y ranges

**Problem:** using "from X to Y" when X and Y don't form a real range.
**Before:** The refactor touches everything from the database layer to the caching strategy to error handling.
**After:** The refactor touches the database layer, caching, and error handling.

### 13. Passive voice and missing subjects

**Problem:** hiding who acts, or dropping the subject entirely.
**Before:** No config file is needed. Results are cached automatically.
**After:** You don't need a config file — the system caches results automatically.

## Style patterns

### 14. Em and en dashes

**Rule:** the final rewrite must not contain em dashes (—) or en dashes (–), unless a genuine writing sample from the user uses them at a similar rate. Replace with a period, comma, colon, parentheses, or rewrite the sentence. Also watch for spaced dashes (` — `) and double hyphens (` -- `) used as dashes. Before returning, search the draft for `—` and `–` and remove each one unless the exemption applies.

### 15. Too much bold text

**Problem:** bolding words and phrases without a clear reason.
**Before:** It uses **OKRs** and **KPIs** alongside the **Business Model Canvas**.
**After:** It uses OKRs and KPIs alongside the Business Model Canvas.

### 16. Lists with bold mini-headings

**Problem:** every list item starting with a bold label and colon, padded into full sentences.
**Before:**
> - **Performance:** Performance has been improved through caching.
> - **Security:** Security has been strengthened with encryption.
**After:** The update adds caching for speed and encrypts data at rest.

### 17. Title case in headings

**Problem:** capitalizing every main word in a heading.
**Before:** ## Database Migration And Rollback Strategy
**After:** ## Database migration and rollback strategy

### 18. Emojis

**Problem:** decorative emojis on headings and list items.

### 19. Curly quotation marks

**Problem:** curly quotes (" ") where the target format uses straight quotes (" ").

## Chatbot patterns

### 20. Chatbot text left in the answer

**Words to watch:** I hope this helps, Of course!, Certainly!, You're absolutely right!, Would you like..., Want me to...?, Should I continue?, let me know, here is a...
**Problem:** a greeting, offer, or closing left in text that should stand on its own — especially easy to leak into docs and PR descriptions.

### 21. Knowledge-limit disclaimers and guesses

**Words to watch:** as of [date], while specific details are limited/scarce..., based on available information, not publicly available, it is believed that
**Problem:** hedging about missing information, then filling the gap with a plausible-sounding guess. State what's actually unknown, or cut the sentence — never present a guess as fact.

### 22. Overly agreeable tone

**Problem:** praising the user or agreeing before giving the answer.
**Before:** Great question! You're absolutely right that this needs a migration.
**After:** This needs a migration because the column type changed.

## Filler and hedging

### 23. Filler phrases

**Before → After:**
- "In order to achieve this goal" → "To achieve this"
- "Due to the fact that it was raining" → "Because it was raining"
- "At this point in time" → "Now"
- "In the event that you need help" → "If you need help"
- "The system has the ability to process" → "The system can process"
- "It is important to note that the data shows" → "The data shows"

### 24. Too many qualifiers

**Phrases to watch:** to be fair, it's also possible, could potentially, might arguably, in some cases it may, this is an inference
**Problem:** stacking qualifiers until every claim sounds uncertain. Keep a qualifier only when the source supports it and the meaning needs it.

### 25. Generic positive endings

**Problem:** ending with vague optimism instead of the last useful fact.
**Before:** This sets the team up for a bright future as the platform continues to evolve.
**After:** (Cut it. End on the last concrete fact instead.)

### 26. Too many hyphenated word pairs

**Words to watch:** third-party, cross-functional, client-facing, data-driven, decision-making, well-known, high-quality, real-time, long-term, end-to-end
**Problem:** hyphenating these everywhere. Keep the hyphen before a noun (`a real-time system`), drop it after (`the system runs in real time`).

### 27. Pretending to reveal a deeper truth

**Phrases to watch:** The real question is, at its core, in reality, what really matters, fundamentally, the deeper issue, the heart of the matter
**Problem:** dressing up an ordinary point as a hidden truth.

### 28. Announcing the next point

**Phrases to watch:** Let's dive in, let's explore, let's break this down, here's what you need to know, without further ado, heads up, quick note
**Problem:** announcing the next point instead of just stating it.
**Before:** Let's dive into how caching works here. Here's what you need to know.
**After:** The cache has three layers: request memoization, the data cache, and the router cache.

### 29. A heading repeated in the first sentence

**Problem:** a heading followed by a line that just restates it before the real content starts. Cut the restating line.

### 30. Writing about the previous version

**Problem:** docs and comments describing what changed instead of what's true now. Save "what changed" for changelogs and migration guides.
**Before:** This function replaces the old approach of iterating through all items, which was O(n²).
**After:** This function uses a hash map for O(1) lookups.

### 31. Forced punchlines and dramatic fragments

**Problem:** turning every sentence into a dramatic closing line. One short sentence for emphasis is fine; a row of fragments feels forced.

### 32. Formulaic sayings

**Words to watch:** X is the Y of Z, X becomes a trap, X is not a tool but a mirror, the language of, the currency of, the architecture of
**Problem:** dressing an ordinary claim up as a saying that sounds deep but adds no detail. State the specific claim instead.

### 33. Fake-candid openings

**Phrases to watch:** Honestly?, Look, Here's the thing, The thing is, Let's be honest, Real talk
**Problem:** a staged pause or claim of honesty before a routine point. State the point directly.

### 34. Answering objections no one raised

**Phrases to watch:** This isn't (mainly/really) about, I'm not saying/arguing/trying to, To be clear, Don't get me wrong, This is not to say
**Problem:** answering an objection that appears nowhere else in the text. Remove the unsupported defense; if it contains a real claim, state that claim directly.

### 35. Rejecting fake alternatives

**Phrases to watch:** A tempting option/approach would be, One might be tempted to, An obvious approach would be, You might think... but, It would be easy to just
**Problem:** introducing an option no reader would consider, rejecting it in a clause, and never mentioning it again — often a leftover drafting idea. State the real constraint directly instead.

## Check for false positives

Do not treat any of these as proof of AI writing by itself:

- **Perfect grammar and consistent style.** Polish isn't AI.
- **Formal or academic words.** §7 lists *specific* overused words — don't simplify every formal word.
- **Common transition words in isolation.** One *however* or *additionally* is not a tell; piling them up is.
- **Curly quotes or em dashes alone.** Only count as evidence stacked with other tells.
- **One short sentence for emphasis.** Flag dramatic fragments only when several appear in a row.
- **Deliberate repeated openings** used for rhythm.
- **Useful limits and disclaimers, real corrections, named objections, replies, FAQ answers.** Keep these.
- **Real alternatives** a reader would actually consider — keep them. Remove only the ones the text dismisses and never uses again.
- **Unsourced claims** — most text is unsourced; that alone proves nothing.
- **Secondhand text.** Don't rewrite watched phrases inside quotations, titles, proper names, or examples where the phrase is being discussed, not used.

When unsure, look for several patterns together — one em dash proves nothing; several stock patterns in the same passage is stronger evidence.

### Human details to keep

- Specific, unusual, concrete details.
- Mixed feelings and unresolved tension ("I think this is mostly right, but it bugs me").
- Genuine asides, parentheticals, self-corrections.
- Variety in sentence length — real writing alternates short and long.
- Deliberate first-person judgment calls the writer can explain.

## Rewrite process

Run this silently before returning any qualifying output:

1. Draft normally, as you would without this skill.
2. Check the draft against the patterns above and mark anything that matches.
3. Rewrite: state each point naturally instead of patching one flagged phrase at a time. If a sentence stays awkward, rewrite the paragraph around its main point. Apply the dash rule in §14.
4. Ask two questions before returning it:
   - **"What still sounds AI-generated?"**
   - **"Did the rewrite add or remove any fact, name, number, date, quote, citation, ranking, or other claim?"**
   Treat any unsupported addition or lost claim as an error and fix it.
5. Return only the final text — no diff, no pattern list, no "here's what I changed" — unless the user asks to see the reasoning.

## Source

Based on [Wikipedia: Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing), maintained by WikiProject AI Cleanup, and adapted from [blader/humanizer](https://github.com/blader/humanizer) into a standing session behavior for Forge.
