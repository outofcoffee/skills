---
name: macos-appkit-window-ux
description: Review and improve macOS AppKit window code for idiomatic Apple HIG layout, Auto Layout constraints, resizing, scrolling, typography, controls and accessibility. Use for NSWindow, NSStackView and NSScrollView code reviews, code-only constraint diagnosis, windows that clip or grow unexpectedly, and requests for native or polished macOS UX. Use code and screenshot evidence together when available, and support code-only reviews when no screenshot exists. Consult HIGAgentSkills, inspect the available code and evidence, and verify changes with resize tests and rendered evidence when tools permit.
---

# macOS AppKit window UX

Use this skill for native macOS window review and improvement, with or without a screenshot, especially for `NSWindow`, `NSStackView`, `NSScrollView`, `NSTextField`, `NSButton`, and custom chart views. Code-only AppKit reviews are in scope. It covers AppKit implementation patterns; do not apply those patterns unchanged to iOS, UIKit, or SwiftUI.

The desired result is a calm, readable native window, not a custom visual theme. “Premium” is a user goal, not an Apple HIG measurement. Explain design choices in plain language and distinguish them from sourced Apple guidance.

## 1. Establish the review scope

- Inspect the available evidence: the real window controller and its constraints for code review, and a screenshot when visual hierarchy or appearance is the subject. Code-only review is sufficient for constraint diagnosis; screenshot-only review is limited to visible issues and must not claim unseen constraint causes.
- Record whether the user wants a review only or code changes. Do not edit files during a review-only request.
- Identify the window's purpose, variable content, persistent actions, minimum usable size, and keyboard/VoiceOver requirements.
- Do not require a screenshot for an AppKit code review or require code for a clearly scoped visual review. When the available evidence cannot support the requested conclusion, request the specific missing input rather than inventing a diagnosis.
- Check the repository's own instructions, including OpenSpec, documentation, changelog, and commit rules. Behaviour changes may require a spec delta even when the visual intent is unchanged.

## 2. Load the HIG source correctly

Use `https://github.com/justinwetch/HIGAgentSkills` as the reference repository. Do not rely on memory for Apple measurements or rules. Do not vendor its corpus into this skill; follow the repository's license and Apple content notice for any copied material.

1. Read the repository's `SKILL.md` and follow its loading protocol.
2. Reuse an existing clone when its location is known. Otherwise clone `--depth 1` into a session temporary directory, not into the user's project. Do not search the entire home directory for it.
3. Record `git -C <clone> rev-parse HEAD` and the source snapshot named in `SKILL.md`. If the clone may be stale, compare it with `git ls-remote https://github.com/justinwetch/HIGAgentSkills.git HEAD` and update it when appropriate.
4. Save the exact user request as UTF-8 text outside the project and run:

   ```sh
   python3 <clone>/scripts/hig_route.py --request-file <request.txt>
   ```

5. Read every file in the router's `files` list in bounded sections. A subagent can perform the broad read, but the main agent must read the references that directly drive the design.
6. Load directly relevant references even when keyword routing misses them. For this kind of work, commonly include `designing-for-macos`, `windows`, `layout`, `scroll-views`, `typography`, `labels`, `buttons`, `charts`, `accessibility`, `color`, and `materials` when applicable.
7. Check platform frontmatter before applying a rule. The router can match unintended substrings; visionOS gaze rules, for example, do not apply to macOS.

The router output is metadata, not guidance. Do not expand related-topic lists beyond the repository protocol.

## 3. Review against sources, then diagnose the implementation

For each finding, separate:

- **Apple guidance:** a short verbatim clause with its qualifiers and reference path.
- **Implementation diagnosis:** what the current constraints or view hierarchy actually do.
- **Design choice:** the proposed layout, spacing, size, or hierarchy, labeled as a choice rather than an Apple requirement.

Look for evidence of the actual problem. Common AppKit diagnostics include:

- Document constraints attached to the moving clip-view bounds instead of a stable scroll-view frame.
- A required document-bottom equality that makes a window grow to its content instead of scrolling.
- Stack distribution that assigns surplus height to metric rows instead of leaving it below the content.
- A button stretched against its own required content-hugging priority, collapsing the width chain.
- Single-line labels with high horizontal compression resistance, causing clipping or horizontal overflow.
- Critical actions placed at the bottom of a window or section when a header or trailing row would keep them visible.

Do not treat these as universal bugs. Confirm the behavior with frames, constraint inspection, a runtime probe, or a regression test.

Read `references/appkit-layout-patterns.md` for implementation patterns and their cautions.

## 4. Apply native macOS design guidance

Prefer changes that follow the loaded HIG references:

- Keep important content toward the top and leading edge in reading order.
- Use the system window frame and standard controls rather than custom chrome.
- Use system fonts, built-in text styles where appropriate, and semantic label, background, and separator colors.
- Align related elements and group them with negative space, containers, or separators.
- Let labels wrap and rows grow instead of clipping or overlapping text.
- Use standard push buttons with clear verb-led titles and a trailing ellipsis when they open another window.
- Keep persistent actions visible in a header or relevant row rather than stranded at the bottom.
- Align charts with surrounding content, keep essential values visible without hover, and preserve accessibility summaries.
- Support default scrolling gestures and keyboard behavior. Make overflow apparent, avoid nested vertical scroll views, and do not add decorative scroll-edge effects.

For variable-height content, consider **both resizing and vertical scrolling**. Resizing lets the person use the available space; scrolling handles content that exceeds it. A fixed-size window can be appropriate for genuinely fixed content, but do not use it to hide a layout problem.

Do not invent margins, minimum sizes, font sizes, or spacing values and attribute them to Apple. Project values such as 24 pt margins or a 520×640 initial window are design choices unless a loaded reference explicitly states them.

## 5. Verify behavior and appearance

Read `references/verification-checklist.md` and apply the relevant checks.

At minimum, verify:

- The actual minimum frame, initial size, a large size, and a return to the minimum.
- The requested window size does not change unexpectedly during layout.
- The first content stays at a stable top/leading position.
- Row heights remain stable while surplus space collects below the content.
- Long text wraps within the margins without horizontal scrolling or clipping.
- Tall content scrolls, while ordinary data updates preserve a user's scroll position.
- Buttons retain their intrinsic size, remain visible, and perform the correct action.

Use the real controller in regression tests. Calling only a mock layout method is not enough; invoke the same resize delegate path used by AppKit. Remember that `NSWindow.minSize` includes the title bar, so testing a 420×320 content size is not the same as testing a 420×320 window frame.

Keep rendered screenshot checks in the workflow when tools permit; they complement code and constraint inspection rather than replacing it. Render the actual AppKit content at several sizes when possible and inspect the images. Headless rendering can omit native button chrome or produce appearance artifacts. State those limits and verify omitted controls through frames and action tests. Do not claim a visual check passed when the evidence does not show it.

When attaching images to GitHub, use the `github-attach-images` skill, meaningful alt text, and matching local paths in the Markdown and `--attach` arguments.

## 6. Run project checks and report honestly

- Run the full relevant test suite, not only the new tests.
- Run the repository's spec validation and concurrency checks when present.
- Run release packaging when layout or compiler warnings are part of the request, and inspect the complete log for warnings.
- Update specs and user documentation for behaviour changes. Follow the repository's changelog rule; do not edit a changelog when its instructions reserve it for the release process.
- Use conventional, imperative commit messages with British English and no agent attribution.

Report in this order:

1. **Source:** HIG repository commit and snapshot used.
2. **Findings:** sourced rule, implementation diagnosis, and design choice for each important issue.
3. **Changes:** what changed in the view hierarchy and constraints.
4. **Verification:** commands, test counts, resize sizes, and rendered evidence.
5. **Remaining checks:** real-app appearance, Accessibility Inspector, keyboard/VoiceOver, light/dark appearance, and Increase Contrast when they were not actually performed.

Never claim a manual accessibility or visual check that was not performed.
