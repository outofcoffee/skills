# Verification checklist

Use the checks that apply to the change. Record commands and observed results; do not turn an unrun check into a claim.

## Resize matrix

Exercise the real window controller at:

1. The actual `window.minSize` frame.
2. The initial content size.
3. A substantially larger width and height.
4. A return to the minimum frame.
5. A short height with enough content to require scrolling.

`NSWindow.minSize` includes the title bar. Use `setFrame` with `window.minSize` for a true minimum-frame test; `setContentSize` tests a different quantity.

Invoke the same `windowDidResize` delegate path used by the running app. A test that calls only a separate mock layout method does not verify the production callback.

For each size, check:

- The content view keeps the requested width and height within a small display-scale tolerance.
- The first section's visual top offset remains at the intended margin.
- Section width equals available content width minus the intended margins.
- Chart and control heights do not stretch to consume surplus height.
- Long labels wrap and remain inside the content margins.
- Horizontal scrolling is disabled when the design requires it.
- The document is taller than the viewport when content overflows.
- Surplus space remains below the content when the window is taller than the document.

Use `convert(_:to:)` to compare frames in window content coordinates. Accounting only for a document's local frame can hide clip-view offset problems.

## Scroll behavior

- Scroll away from the top, apply a routine data update with the same section shape, and verify the offset is preserved.
- Verify the intended behavior after resizing. If resizing restores the top, test that explicitly.
- Check that adding or removing a section recalculates the spacer and scrollable height.
- Check disconnected, empty, and restored content states when the window has them.

## Controls and accessibility

- Activate every repeated action and verify it receives the correct identifier.
- Check button placement, intrinsic size, and that long headings do not overlap the button.
- Verify unique accessibility labels and logical keyboard navigation order.
- Preserve chart accessibility summaries and essential visible values.
- Run Accessibility Inspector and keyboard/VoiceOver checks when available. Otherwise list them as remaining manual checks.

## Rendered evidence

A temporary AppKit test can render the real content view:

```swift
window.setContentSize(size)
window.contentView?.layoutSubtreeIfNeeded()
controller.windowDidResize(Notification(name: NSWindow.didResizeNotification, object: window))
let pdf = contentView.dataWithPDF(inside: contentView.bounds)
try pdf.write(to: outputURL)
```

Convert the PDF for inspection:

```sh
sips -s format png input.pdf --out output.png
```

Inspect narrow, initial, and large renders. Look for clipped leading text, unstable vertical position, excessive gaps, unreadable contrast, and missing scroll affordances.

Headless PDF export can omit `NSButton` chrome or produce appearance artifacts. Record that limitation and use frame/action tests for omitted controls. If an optional visual change makes the render illegible, investigate it rather than attaching the image as proof of success. Remove temporary probe tests before running the final suite.

When attaching evidence to GitHub, use the `github-attach-images` skill. Reference the same local path in Markdown and `--attach`, and provide descriptive alt text.

## Project checks

Run the relevant commands from the repository instructions. Typical checks include:

```sh
swift test
npx openspec validate --all --strict
concord ci
./Scripts/package-app.sh release
```

Use the commands that actually exist in the project. Inspect packaging output for compiler warnings as well as errors. Run `git diff --check`, remove temporary files, and confirm the working tree contains only intended changes.

Update OpenSpec deltas, tasks, design notes, and user documentation when behavior changes. Follow the repository's changelog instructions rather than editing a changelog by habit.
