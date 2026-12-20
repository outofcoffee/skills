---
name: architecture-diagram
description: Create detailed, reviewable architecture documents and Mermaid diagrams that show components, boundaries, data flow, durable state, failure and recovery paths. Use whenever the user asks for an architecture diagram, system design, cloud architecture, data-flow diagram, Mermaid diagram, or a technical architecture note; favour explicit component subgraphs, labelled arrows and design notes over a bare visual.
---

# Architecture diagrams and notes

Produce a Markdown architecture note with a Mermaid diagram and concise design notes. The diagram should explain how work moves through the system, not merely list components.

## Workflow

1. **Establish scope and audience.** Separate an architecture sketch from a behaviour specification. Do not invent requirements, claim validation you did not perform, or present a draft as settled design.
2. **Identify components and boundaries.** Group related components into subgraphs such as API, durable state, dispatch, execution and observability. Give each component a role that a reader can understand without reading the implementation.
3. **Draw the data flow.** Use `flowchart LR` for left-to-right reading or `flowchart TD` for top-to-bottom reading. Give every node a unique ID and a readable label. Label edges with the data or action crossing them — `item + outbox transaction`, `RunTask`, `stdout/stderr` — rather than generic words such as `calls` or `uses`.
4. **Make durability and failure visible.** Show durable stores, transactions and outboxes, asynchronous handoffs, retries, dead-letter paths and recovery or reconciliation where relevant. Distinguish a fast-path event from the durable record that can recover it.
5. **Add design notes.** Explain why the shape was chosen, important trade-offs, operational constraints and follow-up work. Link related specifications, documentation or tickets when they exist.

## Output shape

Use this structure unless the user asks for something else:

````markdown
# [Architecture title]

> Draft architecture sketch — [companion context, if any].

```mermaid
flowchart LR
  Caller["Caller"]

  subgraph API["API"]
    Handler["Validate and serve durable state"]
  end

  subgraph State["Durable state"]
    DB[("Durable store")]
  end

  Caller -->|request| Handler
  Handler -->|state transaction| DB
  Handler -->|response| Caller
```

## Design notes

- Explain the most important architectural decision.
- Call out durability, failure and recovery behaviour.
- Name trade-offs and any follow-up work.
````

## Quality checklist

- Every component has a role and every arrow has a labelled data or action flow.
- Durable state and transactional boundaries are explicit.
- Asynchronous handoffs and recovery paths are not hidden.
- Design notes explain trade-offs and follow-ups rather than repeating the diagram.
- Mermaid syntax is valid, Markdown links resolve, and no secrets or unsupported claims are included.
- If the result is only a sketch, label it as such.

## Example

Read `references/cloud-factory-example.md` for a detailed example of the desired style. Use it as a style reference, not as a requirement to copy its AWS-specific components.
