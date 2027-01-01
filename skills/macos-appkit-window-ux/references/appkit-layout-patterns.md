# AppKit layout patterns

These are implementation patterns from the Spinloop Desktop metrics-window repair, reviewed with HIGAgentSkills commit `2206ff9` and Apple source snapshot 2026-09-12. They are diagnostic starting points, not universal Apple rules. Revalidate the sources in future sessions, check the target SDK, and verify the resulting frames.

## Stable scroll-document constraints

A scroll document can move when its constraints are attached to `scrollView.contentView` with margins. The clip view's bounds origin can change during layout, which moves the visible content and can clip its leading edge.

Use the scroll view's own leading, trailing, and top anchors for the document's outer constraints, then inspect the resulting clip and document frames. Pin the scroll view itself to all four edges of the window content view.

Do not assume UIKit's `contentLayoutGuide` and `frameLayoutGuide` APIs exist on `NSScrollView`. Check the AppKit SDK and deployment target instead of copying UIKit examples.

## Avoid required document-bottom equality

A required constraint such as:

```swift
document.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor)
```

can make the window grow to the document's intrinsic height. That prevents a short window from staying short and scrolling.

Prefer a layout that allows the document to exceed the viewport. One approach is a bottom spacer whose height is recalculated after content changes and during `windowDidResize`:

```swift
spacerHeight.constant = 0
contentStack.layoutSubtreeIfNeeded()
let contentHeight = contentStack.fittingSize.height
let viewportHeight = scrollView.contentSize.height
spacerHeight.constant = max(0, viewportHeight - contentHeight)
contentStack.layoutSubtreeIfNeeded()
```

When content fits, the spacer absorbs unused height below the sections. When content overflows, its height is zero and the document extends beyond the viewport. This is one implementation option; a native collection or another layout container may be a better fit for a different window.

Define scroll-position behavior explicitly. Ordinary data updates should not unexpectedly return a reader to the top. Resize behavior should also be intentional and covered by a test.

## Stack alignment and margins

`NSStackView` distribution and alignment can assign extra height to arranged views. A flexible bottom spacer can keep that space below the content, but duplicate leading/trailing constraints can bypass stack edge insets or give sections their intrinsic width instead of the available width.

Inspect the actual section frames after layout. Check:

- The document width follows the scroll view.
- Sections have the intended width after margins.
- Labels and charts align at the same leading edge.
- Extra height does not change row heights.
- The bottom spacer grows only when content fits.

Use leading and trailing anchors rather than fixed left and right anchors so the layout can mirror for right-to-left locales.

## Button width and placement

A standard `NSButton` has an intrinsic size. Required leading and trailing constraints can conflict with required horizontal content-hugging priority and collapse the surrounding width chain to the button's width.

Keep the button at its intrinsic size and place it in a horizontal header stack with a trailing alignment. Give a long heading low horizontal compression resistance so it can wrap instead of pushing the button out of the window.

Use a standard rounded push button for an in-app action. Append an ellipsis when the action opens another window. Give repeated actions unique accessibility labels and useful tooltips, such as `View Logs for engine-21`.

## Wrapping labels

Default single-line `NSTextField` behavior can force horizontal clipping for long identities or localized text. A starting configuration is:

```swift
label.maximumNumberOfLines = 0
label.lineBreakMode = .byWordWrapping
label.usesSingleLineMode = false
label.setContentHuggingPriority(.defaultLow, for: .horizontal)
label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
label.setContentHuggingPriority(.required, for: .vertical)
label.setContentCompressionResistancePriority(.required, for: .vertical)
```

Verify the resulting height and width at the minimum frame. These priorities are not a substitute for testing; adjust them when the actual layout clips, overlaps, or grows unexpectedly.

## Hierarchy and materials

Use system fonts and semantic colors to distinguish primary headings, secondary group labels, and supplementary metadata. One-point separators drawn with `NSColor.separatorColor` can group sections without custom cards.

Avoid custom window frames, decorative content-layer glass, and arbitrary shadows. Standard materials and controls already adapt to appearance and accessibility settings. Test any custom drawing in light mode, dark mode, and increased-contrast contexts before keeping it.
