---
name: understand-arch
description: Reverse-engineers architecture from an existing codebase when no architecture doc exists. Produces a complete architecture document with Mermaid diagrams.
---

# Forge — Understand Architecture Skill

**Announce at start:** "I'm using the Understand Architecture skill to reconstruct the system design from code."

<HARD-GATE>
All architectural claims must be traceable to actual files. Every component, dependency, and data flow in the output must reference the source file and line number where it was discovered. Never invent architecture.
</HARD-GATE>

## When to Use This vs. Architecture-Doc

- **understand-arch**: Existing codebase, no docs, need to know what's there
- **architecture-doc**: New feature or system, need to design what to build

---

## The Process

### Step 1: System Boundary Discovery

Read entry points and configuration to establish what this system IS:
- What requests come in? (HTTP endpoints, Kafka consumers, cron jobs, CLI)
- What does it produce? (HTTP responses, DB writes, events, files, external API calls)
- What external systems does it depend on?
- What is its deployment unit? (container, Lambda, process)

### Step 2: Component Identification

Read source code structure to identify logical components:

```
For each top-level package/module/directory:
  - What is its responsibility?
  - What does it depend on?
  - What depends on it?
  - What data does it own?
```

Map to standard layers:
- API / Interface layer (controllers, handlers, consumers)
- Application / Service layer (business logic, orchestration)
- Domain layer (entities, value objects, domain services)
- Infrastructure layer (repositories, clients, adapters)

### Step 3: Data Model Reconstruction

Read database migrations, ORM entities, or schema files to reconstruct:
- Core entities and their attributes
- Relationships (FK, one-to-many, many-to-many)
- Key indexes
- Notable constraints

### Step 4: Integration Mapping

Identify all external integrations:
- Inbound: APIs called by others, event subscriptions
- Outbound: APIs this system calls, events published, DB writes to shared stores
- Auth: How each integration authenticates

### Step 5: Diagram Generation

Produce at minimum:

**1. System Context Diagram** (C4 Level 1)
```mermaid
graph TD
    User[User / Client]
    System[This System]
    ExtA[External System A]
    ExtB[External System B]
    DB[(Database)]

    User -->|HTTP| System
    System -->|REST| ExtA
    System -->|Events| ExtB
    System -->|Read/Write| DB
```

**2. Component Diagram** (C4 Level 2)
```mermaid
graph LR
    subgraph System
        API[API Layer]
        SVC[Service Layer]
        DOM[Domain Layer]
        REPO[Repository Layer]
    end
    Client --> API
    API --> SVC
    SVC --> DOM
    SVC --> REPO
    REPO --> DB[(DB)]
```

**3. Data Flow Diagram** (for primary use case)
```mermaid
sequenceDiagram
    participant C as Client
    participant A as API
    participant S as Service
    participant R as Repository
    participant D as Database
    C->>A: POST /resource
    A->>S: process(request)
    S->>R: save(entity)
    R->>D: INSERT
    D-->>R: id
    R-->>S: saved entity
    S-->>A: result
    A-->>C: 201 Created
```

### Step 6: Architecture Report

Produce the document at `docs/arch/YYYY-MM-DD-system-architecture.md`:

```markdown
# System Architecture: [System Name]
Reconstructed: [date]
Source: reverse-engineered from codebase

## System Overview
[What this system does in 3 sentences]

## System Context
[Context diagram]

## Components
[Component diagram + table of components with file references]

## Data Model
[ER diagram or table of entities]

## Integration Points
[Table: integration, direction, protocol, auth, file reference]

## Primary Flows
[Sequence diagrams for top 2-3 flows]

## Technology Decisions
[Inferred reasons for key technology choices — label as [INFERRED]]

## Gaps and Unknowns
[Things the code doesn't answer — feed into ask-right-questions]

## Risks Identified
[Scalability, reliability, security, maintainability concerns]
```

---

## After Delivery

Offer to:
- Transition into `forge:ask-right-questions` using the gaps identified
- Transition into `forge:product-owner` if a new feature needs to be designed on top of this architecture
- Save the architecture doc as the authoritative reference for subsequent `forge:implementation` work
