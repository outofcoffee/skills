# Agent Skills

A collection of Agent Skills (per the [agentskills.io specification](https://agentskills.io/specification)) — one skill per folder under `skills/`, each with a `SKILL.md`.

## Install

### As a Claude Code plugin

This repository is also a [Claude Code plugin and marketplace](https://code.claude.com/docs/en/plugins), so the whole collection installs as one plugin.

1. Start Claude Code:

   ```sh
   claude
   ```

2. Add this repository as a plugin marketplace:

   ```
   /plugin marketplace add outofcoffee/skills
   ```

3. Install the plugin. This opens its details in the `/plugin` panel, where you choose an install scope — **user** scope makes the skills available in every project:

   ```
   /plugin install outofcoffee@outofcoffee-skills
   ```

   Alternatively, add the marketplace and install in one step (Claude Code v2.1.275 or later):

   ```
   /plugin install outofcoffee --marketplace outofcoffee/skills
   ```

4. Reload plugins when Claude Code prompts you, or restart the session.

5. Confirm the plugin is enabled on the **Installed** tab of `/plugin`, then run a skill using its namespaced name:

   ```
   /outofcoffee:pull-request
   ```

From your shell, the equivalent of steps 2–3 is:

```sh
claude plugin marketplace add outofcoffee/skills
claude plugin install outofcoffee@outofcoffee-skills
```

### With the skills CLI

The happy route for other agents is the [`skills` CLI](https://skills.sh), runnable straight from `npx` — no clone or manual setup required:

```sh
# Install every skill in this collection
npx skills add outofcoffee/skills

# Install just one skill
npx skills add outofcoffee/skills --skill docs-update
```

### Manually

Prefer to work with the files yourself rather than install? Clone the repo and take what you need:

```sh
git clone https://github.com/outofcoffee/skills.git
```

## CI

Every push is linted with [agent-lint](https://github.com/ai-agent-manager/agent-lint) — see [.github/workflows/lint.yml](.github/workflows/lint.yml).

## License

[Apache 2.0](LICENSE)
