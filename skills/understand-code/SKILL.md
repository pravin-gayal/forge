---
name: understand-code
description: Use when asked to explain a specific file, class, method, or service. Produces layered explanation adapted to the question depth needed.
---

# Forge — Understand Code Skill

**Announce at start:** "I'm using the Understand Code skill to analyze this code."

<HARD-GATE>
Read the actual file before explaining it. Never explain code from memory or pattern-matching. If a file path is given, read it. If a class name is given, find and read it.
</HARD-GATE>

---

## Explanation Layers

Adapt depth to what was asked:

| Question Type | Layers to Deliver |
|---|---|
| "What does this do?" | L1 + L2 |
| "How does this work?" | L1 + L2 + L3 |
| "I need to modify this" | All 5 layers |
| "Is this code good?" | L1 + L3 + L4 + L5 |
| "Why does this exist?" | L2 + L5 |

---

### Layer 1 — WHAT (Plain English Summary)

State what this code does in 2-4 sentences a non-expert could understand.

No jargon. No implementation details. What does it accomplish?

Example:
> "This class receives patient records from the Epic FHIR API, validates that required fields are present, maps them to the internal Patient domain model, and saves them to the database."

---

### Layer 2 — WHY (Purpose and Context)

- Why does this code exist?
- What problem does it solve?
- What would break if this were removed?
- Is there anything notable about when/why it was written? (check git log if helpful)

---

### Layer 3 — HOW (Key Logic and Patterns)

Walk through the significant logic:
- What are the key steps in the main execution path?
- What design patterns are being used? (strategy, factory, observer, etc.)
- What are the important algorithms or data structures?
- Where are the branching points and what triggers them?

Reference specific line numbers:
> "At line 47, the validator checks for required FHIR fields before attempting the mapping. If any required field is missing, it throws a `ValidationException` which propagates up to..."

---

### Layer 4 — RISKS (Edge Cases and Danger Zones)

- What inputs or states can cause this to fail?
- Are there any silent failure modes? (returns null, swallows exceptions)
- What assumptions does this code make that could be violated?
- Race conditions, concurrency issues?
- What happens under high load or with large data volumes?
- Security concerns (unsanitized input, credential handling)?

Flag with severity:
- **[CRITICAL]** — could cause data loss or security breach
- **[WARNING]** — could cause incorrect behavior in certain conditions
- **[NOTE]** — worth knowing but unlikely to cause problems

---

### Layer 5 — CONNECTIONS (Dependencies and Impact)

- What calls this code? (callers / consumers)
- What does this code call? (dependencies)
- What data does it read and where from?
- What data does it write and where to?
- What events does it publish or consume?
- If this changes, what else might break?

Produce a dependency map where relevant:
```
CallerA (src/service/X.java:34)
CallerB (src/consumer/Y.java:89)
    → [this file]
        → DatabaseRepository (src/repo/Z.java:12)
        → KafkaProducer (src/events/E.java:56)
        → ExternalApiClient (src/client/C.java:78)
```

---

## After Explanation

Offer next steps based on what was asked:
- "Would you like me to trace a specific execution path through this code?"
- "Should I identify what tests exist for this code and what gaps there are?"
- "Do you want me to assess what would need to change to support [X]?"
