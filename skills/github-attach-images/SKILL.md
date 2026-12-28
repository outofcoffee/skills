---
name: github-attach-images
description: Get screenshots, images and videos to actually render inside GitHub issues, pull requests and comments, uploaded straight from the command line with the GitHub CLI's repeatable --attach flag — inline Markdown embedding, alt text, before/after evidence in a PR, bug-repro screenshots, native macOS menu capture with screencapture and Accessibility/System Events, format and size limits, and fallbacks for older gh versions or repositories without upload access. Use whenever an agent has an image or video a reviewer should see on GitHub — "attach the screenshot", "show a before/after", "post proof it works", "embed this recording", or any time you are about to paste a local file path into an issue or PR body — even if the user doesn't mention gh or the word "attach".
---

# Attaching images to GitHub issues and pull requests

A screenshot sitting on your local disk tells the reviewer nothing, and a local path pasted into an
issue body renders as a broken image for everyone but you. Upload the file and let GitHub render it.
Since **gh v2.99.0** the GitHub CLI has a repeatable `--attach` flag that uploads a local image or
video and writes the resulting URL into the body of the issue, pull request or comment being
created or edited — one command, rendered inline, exactly as if it had been dragged into the browser.

## Requirements

- `gh --version` ≥ 2.99.0. If older, upgrade with your package manager, such as `brew upgrade gh` —
  the rest of this skill assumes the flag exists.
- **Push (write) access to the repository.** Uploads ride on the same credentials gh already uses
  (`gh auth login` token or `GH_TOKEN`), and GitHub only accepts media from people who can write to
  the repo.
- GitHub.com and GitHub Enterprise Cloud. GitHub Enterprise Server did not support `--attach` as of
  its release — use the fallbacks at the bottom if uploads fail there.
- **Confirmation before publishing.** Triggering this skill does not authorise issue, PR, review, or
  comment creation or edits. Confirm the destination and media with the user first. Review every
  attached image, video, and audio track for sensitive content, not only native-menu captures.
  Public-repository attachments may be accessible without authentication and cannot reliably be recalled.

## The core pattern

`--attach` is supported by many body-writing commands. Common examples include `gh issue create`,
`gh issue edit`, `gh issue comment`, `gh pr create`, `gh pr edit`, and `gh pr comment`. Run
`gh <command> --help` to confirm support in the installed version.

```sh
# File the bug with its screenshot in one command
gh issue create --title "Login spinner never settles on error" \
  --body "Seen every time credentials are wrong:" \
  --attach './login-error.png#The login form stuck on its loading spinner'

# Attach to an existing issue or PR afterwards
gh pr comment 456 --attach ./repro.mov
```

Repeat the flag for more than one file (`--attach ./a.png --attach ./b.png`), up to 50 files per
command, but never the *same* file twice in one command.

### Alt text

Add alt text after a `#` on the path (quote the argument so the shell doesn't eat it):

```sh
gh issue comment 123 --attach './before.png#Settings screen with the dark-mode toggle off'
```

Omit it and gh falls back to the filename — fine for `after.png`, useless for
`Screenshot 2026-10-24 at 11.02.45.png`. Alt text describes the image for screen readers and for
readers when the image fails to load, so give every content-bearing image real alt text; a
filename-derived fallback is not a substitute. Alt text is not supported on video files.

## Embed inline, don't append

If the body text already references the local image you attach, gh **rewrites that reference in
place** — the image Markdown and its alt text are kept, and no second copy is appended. Any attached
file the body does *not* reference is appended to the end of the body, in flag order, which usually
reads badly. Video embeds are exceptions: a standalone video reference can become a bare player URL
without its alt text, and an inline video reference can become a link; see **Videos** below. Write the
body first with ordinary local image links, then attach the same paths:

```sh
cat > body.md <<'MD'
## Before / after

Before the fix, the login spinner never settled:

![Login form stuck on its loading spinner](./before.png)

After, it shows the validation error immediately:

![Login form showing the "invalid credentials" error](./after.png)
MD

gh pr create --title "fix: settle login spinner on error response" \
  --body-file body.md \
  --attach ./before.png --attach ./after.png
```

This also means you can write and locally preview a body file whose images render from disk, then
post it unchanged. For images:

- The reference is rewritten wherever the body comes from — `--body`, `--body-file`, stdin, or the
  editor.
- For a rewritten reference the alt text comes from the Markdown; the `#` alt text on the flag only
  applies to files that get appended. Video player conversion can discard alt text as described above.

### Native macOS menus and agent-operated verification

For menu-bar and other native AppKit UI, use macOS `screencapture` with Accessibility rather than relying only on rendered mockups. Read [`references/macos-menu-capture.md`](references/macos-menu-capture.md) for permission checks, System Events commands, concurrent timed capture, region captures, cropping, and troubleshooting. Use `swift scripts/window-list.swift YourApp` to list menu-layer candidates and their on-screen status before capturing, then confirm the menu in the image itself.

The agent should open the menu itself and inspect the captured result, not ask the user to navigate it. Ask the user only for requirements the agent cannot satisfy itself, such as unlocking the Mac or approving Accessibility or Automation. Screen Recording, App Management, Accessibility, and Automation are separate permissions; do not treat one as granting the others. Label representative fixture data, and crop unrelated or sensitive content before attaching the image.

### Terminal/CLI projects

Use the termshot tool at https://github.com/outofcoffee/termshot (the author's own tool) to generate
screenshots if this is for a terminal/CLI project.

### Videos

To embed a video as a playable player rather than a link, the reference `![](./demo.mp4)` must be
the **only content in its paragraph**. Inside a sentence it degrades to a plain link.

## Formats and size limits

- Supported: PNG, JPEG, GIF, WebP, SVG, MP4, MOV, WebM. Only images and media — a log file or
  archive cannot be attached this way; commit those or paste excerpts as text.
- 10 MB per image or GIF; videos 10 MB on Free plans, 100 MB on paid plans.

Check before attaching (`ls -lh ./screenshot*.png`) — a full-resolution retina screenshot can slip
over 10 MB. Shrink images into a new file with
`sips --resampleWidth 1600 --out resized.png file.png` (macOS), preserving the original, and re-record
or trim videos rather than retrying an upload that will be rejected.

## Gotchas and recovery

- **Don't blind-retry a failed `gh pr create`.** Uploads normally happen before the PR is created,
  but if the command fails part-way, check `gh pr view` / `gh pr list --head "$(git branch
  --show-current)"` before retrying so you don't file a duplicate PR. When in doubt, create the PR
  plain and add the media afterwards with `gh pr comment N --attach ./shot.png`.
- **Path matching:** gh rewrites matching local image references in the body. Use identical path
  strings in the Markdown and `--attach` to make matching deterministic; otherwise the image may be
  appended at the end instead of embedded where you wrote it.
- **Screenshots from tools:** have the browser/simulator tool save into a dedicated directory (e.g.
  `$(mktemp -d)`) and pass those paths — don't scrape the file back out of tool output.

## Fallbacks when `--attach` isn't available

1. **Old gh** — upgrade with your package manager, such as `brew upgrade gh`. Do not hand-roll
   uploads against undocumented web endpoints.
2. **Enterprise Server, or an API-only path without media support** — commit the image to the PR
   branch (e.g. `docs/images/fix-login/before.png`) and reference the instance's raw file URL. On
   GitHub.com this is `https://raw.githubusercontent.com/OWNER/REPO/BRANCH/path/to/image.png`.
   GHES URL formats vary, including subdomain isolation, so use the raw URL supplied by that
   instance rather than assuming a path format. Private/internal raw URLs can also require
   authentication and fail to render when embedded; verify visibility in a browser first. The binary
   lives in git history forever, so keep such images small and few.
3. **No write access at all** — GitHub will refuse uploads from your token. Do not paste a local path
   and present it as evidence. Transfer the bytes through an approved file-sharing channel and ask a
   collaborator with write access to upload them, or state that the evidence could not be published.
   Confirm before using an external file-sharing service.
