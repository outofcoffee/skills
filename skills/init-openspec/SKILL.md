---
name: init-openspec
description: Initialise OpenSpec in an existing repository, document its existing capabilities, and offer CI/CD spec validation.
---

# Initialise OpenSpec

When asked to initialise OpenSpec in an existing repository, follow these steps from the repository root:

1. Check whether `openspec/` already exists. If it does, stop without making changes and tell the user OpenSpec is already present.
2. Install OpenSpec in the repository by running `npm install @fission-ai/openspec`.
3. Run `openspec init` in the repository. If either command fails, stop and report the failure rather than proceeding with a partial setup.
4. Inspect the repository's code, configuration, and documentation to identify its actual domains and capabilities. Prepare a proposed list of capability specs, with a brief description of each, grounded in repository evidence. Omit capabilities that cannot be established. Present the list to the user and wait for confirmation before creating any specs; revise it in response to their feedback.
5. After confirmation, create the approved specs under `openspec/specs/`. Format them to match OpenSpec's requirement format: use capability-level spec files with purpose and requirements sections, document each behaviour as a `### Requirement:` entry containing normative `SHALL`/`MUST` language, and add `#### Scenario:` entries with concrete **WHEN**/**THEN** conditions where applicable. Do not invent behaviour or modify application code.
6. Populate OpenSpec's `openspec/config.yaml` with relevant context if needed. If you do, prefer references to existing documentation/sources in the repo rather than duplicating it.
7. Update repository agent instructions so future work uses OpenSpec consistently. If `AGENTS.md`, `CLAUDE.md`, or both already exist, add or update the same concise section in each existing file; if neither exists, create `AGENTS.md`. Preserve existing instructions and avoid duplicating the section. State that OpenSpec must be used for any change that would affect a spec or change existing behaviour, including features, bug fixes, API changes, and configuration changes. State that specs and change archives must be kept in sync, and remind contributors: "Before merging a change, archive the approved OpenSpec change so the specifications under `openspec/specs/` are updated."
8. Summarise the initialisation and specs created, then offer to set up spec validation in CI/CD. Do not change CI/CD configuration unless the user agrees. If they agree, inspect the existing pipeline and make the smallest compatible change to run spec validation.
