---
name: unslop-writing
description: Spot and fix terse, ambiguous AI-generated writing patterns in technical docs. Covers '<verb>s no <object>' constructions, ambiguous pronouns, dense jargon dumps, repeated boilerplate, and software personification, including possessive framing. Complements /human-writing.
---

# Unslop Writing

Fix the terse, ambiguous patterns that mark AI-generated technical documentation. These are distinct from the marketing-prose tells covered by `/human-writing` — they appear in technical docs, command references, and guides where precision matters.

Use alongside `/human-writing` for a complete pass. `/human-writing` catches inflated symbolism, promotional language, and em dash overuse. This skill catches the grammatical terseness that makes technical docs hard to read.

## Pattern 1: '<verb>s no <object>' (terse negation)

### What it looks like

A verb in third-person singular followed directly by "no" and its object, instead of "does not <verb>":

- "The factory **holds no** node credentials"
- "The run **reads no** topology"
- "The section **names no** variable"
- "The gateway **carries no** path"
- "The command **takes no** Spinloop"
- "The stack **creates no** instance, **no** EIP and **no** always-on machine"

### Why it's a problem

1. **Ambiguous subject**: "holds no" forces the reader to infer who or what holds. "The factory does not hold" names the subject explicitly.
2. **Terse to the point of unclear**: "reads no topology" could mean "reads zero topology data" or "does not read topology at all." The "does not" form is unambiguous.
3. **AI tell**: LLMs overuse this construction because it's statistically common in technical writing. Humans write "does not hold" more often.
4. **Compound objects get worse**: "creates no instance, no EIP and no always-on machine" is a run-on of negations. "Does not create an instance, an EIP or an always-on machine" reads as one clear statement.

### How to spot it

Search for the pattern:

```sh
grep -rnE "\b(holds|reads|writes|names|carries|creates|adds|sends|takes|makes|keeps|leaves|finds|uses|gets|sets|puts|sees|knows) no\b" docs/ --include="*.md"
```

Also watch for:
- Verbs ending in "s" immediately followed by "no" (third-person singular + negation)
- "no" used as a determiner before a noun where "does not <verb> a/an <noun>" would be clearer
- Compound negations: "no X, no Y and no Z"

### Alternatives

| Before | After |
|--------|-------|
| holds no node credentials | does not hold node credentials |
| reads no topology | does not read topology |
| names no address | does not name an address |
| carries no path | does not carry a path |
| takes no Spinloop | does not take a Spinloop |
| creates no instance, no EIP and no always-on machine | does not create an instance, an EIP or an always-on machine |
| sends no deploy config or engine credential | does not send deploy config or engine credentials |
| makes no network request | does not make a network request |

**Article rules after "does not <verb>":**
- Plural or uncountable nouns: no article. "does not hold node credentials", "does not read topology"
- Singular countable nouns: use "a" or "an". "does not name an address", "does not carry a path", "does not take a Spinloop"

### Exceptions (keep as-is)

- **Quoted log output**: `error="the request names no model"` is application output, not prose. Keep the original wording.
- **"needs no"**: "needs no token" is standard, concise English. "Does not need a token" is wordier without adding clarity. Keep "needs no" unless the sentence is already dense.
- **"has no" / "is no"**: These are standard verb forms, not the terse pattern. "Has no default" is fine.
- **Code blocks and tables**: Terse negation in code comments or table cells may be intentional for space. Use judgement.

## Pattern 2: Ambiguous pronoun subjects

### What it looks like

A section or paragraph where "it", "they", or "this" has no clear referent:

- "## What **it** does not do" followed by "**It** never starts..." (it = the factory? the run? the command?)
- "**It** reads the repo, metadata only" (it = spinloop hf? the command? the tool?)

### Why it's a problem

The reader must scroll up to infer the subject. In long documents, the referent may be paragraphs away.

### How to spot it

Look for section headings and paragraph openings that start with "It", "They", "This", "These" where the subject isn't named in the same sentence.

### Alternatives

| Before | After |
|--------|-------|
| ## What it does not do | ## What the factory does not do |
| It never starts or stops a node | The factory never starts or stops a node |
| It reads the repo, metadata only | `spinloop hf` reads the repo, metadata only |
| ## What it does not do (in work.md) | ## What these commands do not do |

Name the subject explicitly. "The factory", "the run", "these commands", "`spinloop hf`" — whatever the actual subject is.

## Pattern 3: Dense jargon dumps in opening paragraphs

### What it looks like

An opening paragraph that introduces five or more technical concepts in a single sentence:

> "Give the factory direction, a file of items, and `spinloop factory` runs them at the pace the run declares: each admitted item runs as a one-shot coding agent or, for a workflow `run` step, a POSIX shell command. Agent inference goes through the fleet's gateway, which routes by the model the item names..."

The reader encounters: "direction", "items", "the pace the run declares", "admitted", "one-shot", "workflow run step", "POSIX shell command", "agent inference", "gateway", "routes" — all before understanding what the tool does.

### Why it's a problem

Progressive disclosure is violated. The reader cannot absorb more than 2-3 new concepts at once. Each undefined term increases cognitive load.

### How to spot it

Count the undefined technical terms in the first paragraph. If there are more than 3, it's too dense.

### Alternatives

Lead with the reader's goal in plain language, then progressively disclose:

> "You have a list of tasks you want done. `spinloop factory` works through the list, running a coding agent on each one. Write the tasks in a file, start the factory, and it works through them."

Then introduce gateway, concurrency, workflows, etc. in subsequent sections as needed.

## Pattern 4: Repeated boilerplate in command examples

### What it looks like

Every command example repeats the same connection flags:

```sh
spinloop work add --url http://127.0.0.1:4010 --id fix-parser ...
spinloop work list --url http://127.0.0.1:4010
spinloop work logs --url http://127.0.0.1:4010 fix-parser -f
spinloop work abort --url http://127.0.0.1:4010 fix-parser
```

### Why it's a problem

The repeated `--url` obscures what each command actually does. The reader's eye lands on the boilerplate instead of the command's purpose.

### Alternatives

Set the connection once, then show clean commands:

```sh
export SPINLOOP_WORK_API_URL=http://127.0.0.1:4010

spinloop work add --id fix-parser --prompt "..." --dir ./parser
spinloop work list
spinloop work logs fix-parser -f
spinloop work abort fix-parser
```

Document the flag once in the flags table for users who need it. Don't repeat it in every example.

## Pattern 5: Personification of software

### What it looks like

Software components described with human intentions, decisions, or actions:

- "the flag **stands down**" (flags don't stand down; they're not given)
- "the API **states** it" (APIs return data; they don't state)
- "the gateway **decides**" (the gateway routes; it doesn't decide)
- "the runtime **refuses**" (the runtime returns an error; it doesn't refuse)
- "the factory **knows** nothing" (the factory has no model of; it doesn't know)
- "the project **wants** a file" (the project needs a file; it doesn't want)
- "the run's **own pace**" (abstract possession hiding the concrete setting)

### Why it's a problem

Software has no intentions. Personification obscures the actual mechanism and misleads the reader about how the tool works. "The flag stands down" doesn't tell you what happens; "the flag is not given" does.

### How to spot it

```sh
grep -rnE "\b(stands? down|stands? in|decides?|chooses?|asks?|tells?|says?|states?|refuses?|expects?|knows?|wants?|picks?)\b" docs/ --include="*.md" | grep -v maintainer
```

Check each match: is the subject software (flag, API, gateway, runtime, command) rather than a person? Also search for `'s own` and abstract nouns ("pace", "view") applied to software.

### Alternatives

| Before | After |
|--------|-------|
| the flag stands down | the flag is not needed / is omitted |
| the API states it | the API returns / the error message matches what the API returns |
| the gateway decides | the gateway routes / selects / determines |
| the runtime refuses | the runtime rejects / returns an error / fails |
| the command asks | the command prompts / requires |
| the factory knows nothing | the factory has no model of |
| the daemon expects | the daemon requires |
| a project wants | a project needs |
| picks a node | selects a node |
| stands in for | is used as |
| the run's own pace | optional limits on how many items run at once |

**Rule of thumb**: Replace intention verbs with mechanism verbs. "Decides" → "routes"/"selects". "Refuses" → "rejects"/"returns an error". "Knows" → "has"/"contains". "Asks" → "prompts"/"requires". "Wants" → "needs"/"requires".

For possessive framing, ask: "Which flag, field, or behaviour does this phrase describe?" Name that directly. Don't remove real technical possessives like "the gateway's token" or "the item's ID".

### Exceptions (keep as-is)

- **Quoted output**: Application log messages and error text keep their original wording.
- **UI text**: CLI prompts speaking to the user ("Waiting for confirmation") are fine.
- **"needs no"**: Standard concise English. "Needs no token" is fine; don't rewrite to "does not need a token".

## Workflow

When asked to "unslop" or clean up technical docs:

1. Run the grep for '<verb>s no' (Pattern 1)
2. Search for section headings starting with "What it" or paragraphs starting with "It" (Pattern 2)
3. Read opening paragraphs and count undefined terms (Pattern 3)
4. Look for repeated flags in command examples (Pattern 4)
5. Search for personification verbs and possessive or abstract framing
   applied to software (Pattern 5)
6. Fix each instance, checking article rules (a/an) after "does not <verb>"
7. Run `/human-writing` afterwards for the marketing-prose tells this skill doesn't cover

## Relationship to /human-writing

`/human-writing` covers: inflated symbolism, promotional language, vague attributions, em dash overuse, rule of three, negative parallelisms, AI vocabulary words, and chatbot artifacts.

This skill covers: terse negation, ambiguous pronouns, jargon density, repeated boilerplate, and software personification — patterns specific to technical documentation that `/human-writing` doesn't address.

Use both for a complete pass. Run this skill first for grammatical clarity, then `/human-writing` for tone and style.
