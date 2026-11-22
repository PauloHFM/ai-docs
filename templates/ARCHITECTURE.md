# ARCHITECTURE

<!--
HOW the system is laid out. Not why (that's DESIGN.md), not how to run it (README.md).
Cap: 300 lines. Past that, split into docs/architecture/<subsystem>.md, add an index.md map
(`* [Title](file.md) - one-line summary`), and link with relative Markdown links `[text](path.md)`.
Optional `Review-by: YYYY-MM-DD` triggers a reminder in `scripts/check-freshness.sh`.

Describe boundaries and data flow — the things reading the code doesn't make obvious.
Do not paste a directory tree that `ls` would produce.
Update in the same commit as any change that moves a boundary.

The four sections below are the ones nearly every system needs. The rest are OPTIONAL —
delete the ones you have nothing real to say about rather than leaving a heading with a
placeholder under it, and add sections this system actually needs.
-->

## Overview

<!-- One paragraph: the shape of the system. -->

## Diagram

```mermaid
flowchart LR
  client[Client] --> api[API]
  api --> db[(Database)]
```

## Data flow

<!-- Trace one or two representative requests end to end. This is usually the most
     useful section in the whole file. -->

## Boundaries and contracts

<!-- Where the seams are: what's public API vs. internal, what's stable vs. free to
     change, which modules must not import which. -->

<!-- ============ OPTIONAL BELOW — delete what you can't fill in ============ -->

## Components

| Component | Responsibility | Talks to |
|---|---|---|
| | | |

## State and storage

<!-- Databases, caches, queues, files. What owns what. Where the source of truth is. -->

## External dependencies

| Service | Used for | Failure mode |
|---|---|---|
| | | |

## Cross-cutting concerns

<!-- Auth, logging, error handling, config, feature flags — how each is done, once. -->
