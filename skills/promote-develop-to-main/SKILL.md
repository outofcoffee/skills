---
name: promote-develop-to-main
description: Promote the develop branch to main, using specific rules
---

# End goal

We want the main branch to be stable and up to date with changes in the develop
branch. To get there we first work out how develop relates to main, because the
right action depends on that relationship. In particular, develop can *lag* main
— when commits (releases, hotfixes, docs) land directly on main — and in that
case the job is to back-sync develop up to main, not to promote anything.

# Step 0 — Assess the relationship (always the starting point)

1. Fetch the latest state: `git fetch origin`.
2. Get a clean local copy of both branches: hard-reset local `main` to
   `origin/main`, and update local `develop` to `origin/develop`.
3. Compare the two branches and count:
   - `ahead` = commits on develop that are not on main
   - `behind` = commits on main that are not on develop
4. Classify the relationship:
   - **in-sync** — 0 ahead, 0 behind
   - **behind** — 0 ahead, N behind (develop lags main)
   - **ahead** — N ahead, 0 behind (develop leads main)
   - **diverged** — N ahead and M behind (both have unique commits)

Then take the matching path below.

# Path A — develop is behind main (back-sync)

develop has no unique commits, so main is already a superset. Catch develop up:

1. Fast-forward develop to main: on `develop`, run
   `git merge --ff-only origin/main`. If this is not a clean fast-forward, the
   branches are actually diverged — switch to Path C.
2. Push develop: `git push origin develop`.
3. develop now equals main. There is nothing to promote and no release to cut.
   Report how many commits develop caught up by, and stop.

# Path B — develop is ahead of main (promote)

develop leads main and is a superset of it. Promote it:

1. Monitor CI on develop and confirm all tests and checks pass.
2. If any tests or checks do not pass, do not dismiss them as 'pre-existing' or
   'not related to my changes' — abort and report back to the user.
3. Merge develop into main using the `--ff-only` strategy. No merge commits.
   Clean fast-forward only.
4. Push main: `git push origin main`.
5. Monitor CI on main and confirm all tests and checks pass.
6. Report the outcome to the user, then continue to Releases if it applies.

# Path C — branches have diverged (rebase, then promote)

Both branches carry unique commits. Reconcile before promoting:

1. Rebase the local develop branch onto the local main branch.
2. Push the rebased develop branch to origin.
3. Monitor CI. If any tests or checks fail, abort and report back — do not
   dismiss failures.
4. Once green, merge develop into main with `--ff-only`, push main, monitor CI
   on main, and report — as in Path B steps 3-6.

# Path D — already in sync

Nothing to do. Report that develop and main are already in sync, and stop.

# Releases

IMPORTANT: This section applies only if you completed a promotion in this run
(Path B or Path C) and the repository has a `since.yaml` or `since.yml` file in
its root. If no promotion happened (Path A or Path D), do not release. If the
file does not exist, do not continue with this section.

If the repository has a `since.y[a]ml` file, this indicates that its release
process uses the `since` tool (https://github.com/release-tools/since), which
should already be installed locally and available on the `PATH`. If the `since`
command is not installed locally, report this to the user then abort this
section.

Once the promotion has been completed, switch the local working copy to the main
branch, then run the command:

```bash
since project release
```

This will perform steps like running tests, updating the changelog file,
committing the changelog and creating a git tag.

If the `since` command completes successfully, run the command:

```bash
git push origin main --tags
```

Monitor CI for the release build (for the tag we just pushed) and notify the
user of the outcome.
