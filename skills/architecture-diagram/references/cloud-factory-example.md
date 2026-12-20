# Example: cloud factory architecture

> Draft architecture sketch — companion to a factory-hosting design change.
> This example shows the desired level of detail; adapt the components to the
> system being designed.

The API and item execution have different lifetimes. The API is a stateless,
request-driven Lambda; each admitted item or workflow step gets its own
long-running supervisor. DynamoDB Streams and an EventBridge Pipe provide the
dispatch handoff, while the DynamoDB outbox remains the durable record for
later recovery.

```mermaid
flowchart LR
  Caller["spinloop work / HTTP caller"]

  subgraph API["Factory API Lambda"]
    Handler["Authenticate, validate<br/>and serve durable state"]
  end

  subgraph State["Durable state"]
    DB[("DynamoDB<br/>backlog, records, aborts,<br/>leases and outbox")]
    Logs[("S3<br/>item logs")]
  end

  subgraph Dispatch["Event-driven dispatch"]
    Stream["DynamoDB Streams"]
    Pipe["EventBridge Pipe"]
  end

  subgraph Execution["Item execution"]
    Task["ECS Fargate<br/>one-shot supervisor task"]
    Agent["Harness process<br/>stdout/stderr attached"]
    CW["CloudWatch<br/>supervisor logs"]
  end

  Caller -->|HTTP + bearer token| Handler
  Handler -->|item/state + outbox transaction| DB
  Handler -->|202 Accepted| Caller
  Handler -->|list, log, abort, retry, priority| DB
  Handler -->|read item log| Logs

  DB -->|outbox change| Stream
  Stream -->|dispatch event| Pipe
  Pipe -->|RunTask| Task

  Task -->|launch and supervise| Agent
  Agent -->|stdout/stderr| Logs
  Task -->|conditional state transitions| DB
  Task -->|supervisor output| CW
```

## Design notes

- **The API is durable-state-backed.** The current foreground handler reads a
  `WorkList` in memory; the hosted API must instead read DynamoDB and S3 on each
  request. It must not be wrapped unchanged.
- **The outbox is the durable record; the stream is the fast path.** The API
  writes the item and its outbox record in one DynamoDB transaction. A stream
  event starts the supervisor through EventBridge Pipe, but stream retention is
  approximately 24 hours, so the stream is not the sole recovery mechanism.
- **Recovery is a follow-up.** A future outbox reconciler scans pending records,
  finds missing or stale dispatches, and re-dispatches them with idempotent
  execution and per-item fencing or leases.
- **Supervisors own execution.** A supervisor stays alive to collect harness
  stdout/stderr and update state. ECS Fargate avoids Lambda's invocation limit;
  Lambda is used only for the API hop.
- **Delivery is at-least-once.** Messages and stream records carry item and
  attempt IDs. Execution uses idempotent transitions and per-item fencing
  rather than relying on a single namespace-wide writer.
- **Logs do not depend on task disk.** Supervisor and harness output are shipped
  continuously to S3 or CloudWatch so a task ending does not erase the record.
