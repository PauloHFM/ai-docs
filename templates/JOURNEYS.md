# JOURNEYS

<!--
PILOT (ai-docs ADR-014) — not part of the standard doc set yet, and not seeded by install.sh.
No cap yet: the first real one is what sets it, so note where it wants to grow.
Copy into docs/, then add this to the Conventions in AGENTS.local.md:
  - **Read `docs/JOURNEYS.md` before planning anything a user will see or touch** — every
    option is judged against the journeys it serves or breaks.

The PATHS a person takes through this, told from their side: how they find it, what they do,
what they feel, and what makes them come back or pass it on. It is the pitch — what you would
say to sell this to someone. Features are what gets built to make a path work; they go in
TODO.md, never here.

Test for every line: could the person have said it themselves?
  bad  — "replay export endpoint", "supports OAuth"
  good — "sends the replay of the crash to the friend who caused it"

A path starts BEFORE the product and ends AFTER it:
  library  — the problem that sent them searching, the install, the first real use in their
             own code, the moment it earns its place in the project
  game     — the ad or the friend's link, the first ten seconds, the feeling that keeps them
             playing, the moment they send it to someone
  website  — where they came from and what they wanted, what they see first, the task they
             finish, the reason to return

HUMAN-OWNED. An AI proposes a journey or an edit and waits; it never invents one — what this
is for is a product decision.
NOT how it is built (ARCHITECTURE.md), NOT why it is built that way (DESIGN.md). README.md
keeps the one sentence on what this is and for whom: start from it, do not restate it.
-->

## Who

<!-- 1-3 people, one line each: the situation they are in and what they came for.
     A situation, not a demographic — "has ten minutes on the bus", not "18-34". -->

## Journeys

<!-- One path, one person, start to finish. Numbered, so a TODO item or a test can cite
     `J-01`. Delete a field with nothing real in it rather than writing "N/A". -->

### J-01 — <who>: <what they set out to do, in their words>

- **Arrives from:** <!-- The ad, search, link or recommendation — and what they expect. -->
- **Path:** <!-- What they do and see, in order. Their steps, not the system's. -->
  1.
  2.
  3.
- **Should feel:** <!-- The emotion or UX objective at the moment that matters, and why that
       one. This is what the UI gets designed backwards from. -->
- **Done when:** <!-- Visible from outside: what they now have, or can do. -->
- **Then:** <!-- What brings them back, or what they share, and with whom. -->

## Experience principles

<!-- 3-5 tie-breakers for when two journeys, or two ways of building one, pull apart.
     Each has to be able to lose an argument: "the first race starts within ten seconds,
     even if that means no tutorial" can; "easy to use" cannot. -->
