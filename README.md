# Agent Skills

A collection of Agent Skills (per the [agentskills.io specification](https://agentskills.io/specification)) — one skill per folder under `skills/`, each with a `SKILL.md`.

## Install

### Any agent

The happy route is the [`skills` CLI](https://skills.sh), runnable straight from `npx` — no clone or manual setup required:

```sh
# Install every skill in this collection
npx skills add outofcoffee/skills

# Install just one skill
npx skills add outofcoffee/skills --skill docs-update
```

### Claude Code

This repo is also a Claude Code plugin marketplace. Inside Claude Code, run:

```
/plugin marketplace add outofcoffee/skills
/plugin install skills@outofcoffee
```

This installs every skill as a single plugin, because some of them call each other. Skills are prefixed with the plugin name, e.g. `/skills:docs-update`.

To fetch later changes, run these in a terminal, then restart Claude Code:

```sh
claude plugin marketplace update outofcoffee
claude plugin update skills@outofcoffee
```

### Manual

Prefer to work with the files yourself rather than install? Clone the repo and take what you need:

```sh
git clone https://github.com/outofcoffee/skills.git
```

## CI

Every push is linted with [agent-lint](https://github.com/ai-agent-manager/agent-lint) — see [.github/workflows/lint.yml](.github/workflows/lint.yml).

## License

[Apache 2.0](LICENSE)
