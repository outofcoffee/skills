# Capturing macOS menus and native UI

Use this workflow when an agent needs to verify its own AppKit or menu-bar work. The agent should open the menu itself and inspect the result; do not ask the user to perform the menu navigation. Ask the user only for things the agent cannot do itself, such as unlocking the Mac or approving a permission.

Rendered view comparisons are useful for controlled before/after evidence, but they are not screenshots of the running app. Label them as renders. Label captures that use representative fixture data as test data too.

## Permissions and safety

- **Accessibility** for **OpenCode** or **`/usr/bin/osascript`** is required for System Events to inspect and click UI elements. **App Management is a different permission and does not grant Accessibility access.** If System Events reports `osascript is not allowed assistive access. (-1719)`, ask the user to enable the app in **System Settings → Privacy & Security → Accessibility**.
- **Automation** for the same app to send Apple events to **System Events** may also be required. If macOS reports that the app is not authorised to send Apple events (commonly error `-1743`), ask the user to approve **System Settings → Privacy & Security → Automation** for that app and System Events.
- **Screen Recording** for the process running `screencapture` is required on macOS versions that enforce it for display capture. Grant it if capture is blocked or macOS prompts for it; it does not permit UI automation.
- These are separate grants. App Management alone is insufficient, and raw Quartz input (`CGEvent.post` and `CGWarpMouseCursorPosition`) is not needed for the System Events approach. Prefer System Events for clicks, and verify the result instead of assuming an event was delivered.
- A black image or wallpaper-only image can mean the display slept or locked. Ask the user to unlock it. If needed, run `caffeinate -d -t 900` as a background task to keep the display awake for 15 minutes while the agent works.
- Review every attached image, video, and audio track before publishing. Crop out unrelated windows, notifications, account details, and other sensitive content. Confirm the destination and media with the user first; public-repository attachments may be accessible without authentication and cannot reliably be recalled.

## Capture workflow

1. **Launch the app, prepare its content, and create a fresh output directory.** Check that the required daemon, fixture, or test data is available. If the app's CLI or daemon contract differs from the installed version, use a representative loopback fixture rather than changing the user's engines or configuration. Identify fixture data in the evidence. Create and record a unique directory for every capture so an older file cannot be mistaken for fresh evidence:

   ```sh
   captureDir="$(mktemp -d /tmp/menu-capture.XXXXXX)"
   printf '%s\n' "$captureDir"
   ```

   Save the printed path for subsequent tool calls; shell variables do not persist between separate agent tool calls.
2. **Discover and inspect the status item without clicking it.** Do not assume `menu bar 1` or `menu bar item 1`. This example finds the item by accessibility description across the process's menu bars and logs its actual description, position, and size. Replace the process name and description for other apps:

   ```sh
   osascript <<'APPLESCRIPT'
   tell application "System Events"
       set appProcess to first process whose name is "SpinloopDesktop"
       set statusItem to missing value
       repeat with bar in every menu bar of appProcess
           set matches to every menu bar item of bar whose description is "Spinloop"
           if matches is not {} then
               set statusItem to item 1 of matches
               exit repeat
           end if
       end repeat
       if statusItem is missing value then error "Spinloop status item not found"
       set itemDescription to description of statusItem
       set itemPosition to position of statusItem
       set itemSize to size of statusItem
       log itemDescription
       log itemPosition
       log itemSize
   end tell
   APPLESCRIPT
   ```

   Icon-only items can return `missing value` for `name` even when `description` and `help` are present. A visible title is optional; an explicit accessibility label on the button is recommended. Assign values to variables before logging them; intermediate `get` statements do not print their values.
3. **For a delayed capture, start `screencapture` as a background task before any menu click.** `screencapture -T` blocks until the delay expires, so do not run it and the click sequentially in the same foreground call. Using the unique directory from step 1, the background command is:

   ```sh
   screencapture -m -T 15 -x "/path/from/step-1/menu.png"
   ```

   Then perform step 4 in a separate foreground call and wait for the capture completion notification. Launching capture after opening a menu can dismiss it, and a slow action can miss the timer. For an immediate capture instead, skip this step and perform steps 4–6 after the menu is open.
4. **Open the top-level menu and submenu after capture has started.** AppleScript variables do not persist between `osascript` invocations, so discover the item again rather than assuming a menu-bar index. This example reuses the discovered `statusItem` reference for both clicks:

   ```sh
   osascript <<'APPLESCRIPT'
   tell application "System Events"
       set appProcess to first process whose name is "SpinloopDesktop"
       set statusItem to missing value
       repeat with bar in every menu bar of appProcess
           set matches to every menu bar item of bar whose description is "Spinloop"
           if matches is not {} then
               set statusItem to item 1 of matches
               exit repeat
           end if
       end repeat
       if statusItem is missing value then error "Spinloop status item not found"
       click statusItem
       delay 0.5
       click (first menu item of menu 1 of statusItem whose name begins with "Engines")
   end tell
   APPLESCRIPT
   ```

   Replace the process name, description, and submenu predicate for other apps. `missing value` can be a normal return value from `click`, so verify the resulting window rather than treating it as proof of failure or success. AppKit does not necessarily expose open menus through `every menu` or `every window` of the process. Coordinate clicks through `tell application "System Events" to click at {x, y}` can also return the item that was hit, which is useful for verification.
5. **Inspect menu-layer candidates and wait for any delayed capture to finish.** From this skill's directory, run:

   ```sh
   swift scripts/window-list.swift YourApp
   ```

   The helper prints windows in menu-level layers, including window numbers, layers, owners, names, bounds, on-screen status, and a `menuCandidate` flag. These are candidates, not proof that a menu is open: tooltips and other floating windows can share those layers, and AppKit's on-screen flag does not always match the visible result. Confirm the menu in a fresh image. Pass `--all` to include ordinary windows for debugging.
6. **Require a successful, nonempty new capture.** Check the command's exit status and the file in the unique directory from step 1:

   ```sh
   test -s "/path/from/step-1/menu.png"
   ```

   For an immediate region capture instead of the delayed capture, use a new filename in that same unique directory and check it too:

   ```sh
   screencapture -R 800,0,1120,800 -x "/path/from/step-1/menu-region.png"
   test -s "/path/from/step-1/menu-region.png"
   ```

   `-R<x,y,w,h>` selects the rectangle in screen points. Never attach an older file after a failed or denied capture.
7. **Crop relative to the captured image, not the screen.** This example matches the region capture above: the submenu begins at `x=136, y=114` within that image.

   ```sh
   magick "/path/from/step-1/menu-region.png" -crop 500x561+136+114 +repage "/path/from/step-1/menu-cropped.png"
   ```

   Do not reuse screen coordinates as crop offsets. `CGWindowBounds` and `screencapture -R` use screen points, while ImageMagick crop geometry uses image pixels. On Retina or scaled displays these can differ, commonly by a factor of two. Check `sips -g pixelWidth -g pixelHeight "/path/from/step-1/menu-region.png"` and scale the crop geometry accordingly, or capture the desired region directly to avoid conversion. Visually inspect the result before attaching it with descriptive alt text.

## Troubleshooting

- **Automation is denied:** if Apple events fail with an authorisation error such as `-1743`, approve Automation for the agent or `osascript` to control System Events. Accessibility alone does not grant Automation.
- **No menu in a timed capture:** the action may have completed after the timer. Run capture and clicking concurrently, verify the window state, and capture immediately or use a longer delay.
- **The cursor does not move or clicks have no effect:** synthetic Quartz input may be blocked. Use System Events with Accessibility and Automation permission and verify the clicked item or resulting window.
- **The icon cannot be found by name:** inspect `description`, `help`, `position`, and `size`; icon-only buttons often have no title. Discover the item across menu bars rather than assuming `menu bar 1`.
- **The submenu opens the wrong item:** reuse the discovered `statusItem` reference instead of hard-coding `menu bar item 1`.
- **The menu closes when capture starts:** start `screencapture` before the click as a background task, or verify the open window and capture immediately.
- **The display is black or shows only wallpaper:** wake and unlock the Mac, then recapture. Do not attach a blank image as evidence.
- **The capture failed or the image is stale:** check the command's exit status, use a new unique output directory, and require a nonempty newly created file before inspecting or attaching it.
- **The crop is outside the image or selects the wrong region:** check whether the offset is relative to the captured image and whether Retina scaling requires pixel conversion.
- **The app has no engine rows or shows a connection error:** check the app/daemon contract and fixture before capturing. A real menu capture with representative data is more useful than a disconnected menu presented as a working feature.
