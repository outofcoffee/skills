# Repository guide

## Layout

- This repo is a collection of Agent Skills, not an application. Each skill lives in `skills/<skill-name>/SKILL.md`; there is no package manifest or build step, and CI has no separate test suite.
- `SKILL.md` requires YAML frontmatter with `name` and `description`; `name` must match the skill directory. Keep bundled resources relative to the skill directory.
- Some skills invoke other skills by name. The Claude Code marketplace installs the collection as one plugin, so preserve those cross-skill references.

## Evals

- Evals use the agentskills.io JSON-based format: `skills/<skill-name>/evals/evals.json`, containing `skill_name` and an `evals` array. Entries use `id`, `prompt`, and `expected_output`, with optional `files` and `assertions`. See the [agentskills.io eval guide](https://agentskills.io/skill-creation/evaluating-skills).
- Run them with [agent-skills-eval](https://github.com/darkrishabh/agent-skills-eval): `npx agent-skills-eval ./skills --target <model> --judge <model> --baseline`. Configure an OpenAI-compatible provider and API key as described in the runner README.

## Validation

- From the repo root, run `agent-lint check --root skills`. CI runs this on every push; see `.github/workflows/lint.yml` for installation.
- `.agent-lint.yaml` intentionally allows Claude Code frontmatter such as `disable-model-invocation` in `skills/pr-merge-on-green/SKILL.md`. Keep that field and the config.
- `.agent-lint-ignore.yaml` suppresses `skill/reference-missing` for `skills/github-attach-images/SKILL.md` because its example image paths are illustrative. Do not treat those examples as real paths or remove the ignore without checking lint.
