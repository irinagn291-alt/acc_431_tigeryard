<!-- gf-brief source=d7d799321a85ff4072a756cbd4d76ca3567e7816ae93fca822464f8d32960815 written=2026-11-30T20:32:51+03:00 -->
# TigerYard
## What it is
TigerYard is a one-tap hop across a winter field. You move forward only onto bright, untouched snow, and each clean landing adds depth. It is for someone who wants a short, quiet run and a record of how far they got.

## Launch and onboarding
A cold launch shows a full-screen splash with placeholder blocks. After a brief moment a spinner appears. VoiceOver names this moment "Loading the snow". There is no other visible title on that screen.

The first time the app is opened, three pages follow. A counter reads "1 of 3", then "2 of 3", then "3 of 3".

1. "One tap on fresh snow". "A quiet hop across a winter field. You move forward, and the snow you leave packs behind you." The button is "Next".
2. "Hop while it is bright". "The bright cell is the only one that holds. Tap once and the landing does the rest." The button is "Next".
3. "Keep the chain going". "Each clean landing adds depth. Packed snow or a ridge ends the run." The button is "Continue".

"Continue" leaves the intro and opens the snow field with a run already started. The status reads "Bright snow is ready. Tap Hop." Later launches skip the three pages and return to the snow field, including any run that was still open.

## Screens
### Snow field
This is the home screen. It has no navigation title. A winter lane fills the background. Snow cells are labeled "Fresh", "Packed", or "Ridge". The cell that can be landed on is drawn brighter than the others. A small figure stands on the lane. Falling snow follows the density chosen in Controls.

The top bar shows the caption "Depth" and the current depth as a number. Under that, a status line changes with the run:

- "The snow is clear. Start a run."
- "Bright snow is ready. Tap Hop."
- "In the air. The bright snow is the landing."
- "Still in the air. That extra tap does nothing."
- "Too soon. Wait until the bright snow is close."
- "Nothing is on the snow yet. Start a run."
- "Clean landing. Tap Hop when the next bright snow is close."
- "That landing did not count."
- "That snow did not hold. Depth stays where it was."
- "The run is ready."
- "Saved runs are gone. Start a run when you want fresh snow."

"Records" opens the Depth sheet. A gear button, named "Controls" for VoiceOver, opens the Controls sheet.

The bottom bar shows "Best" plus the best depth, then a phase and the day's date, separated by a middle dot. The phase is "Clear" when no run is open, "Perched" while waiting, "In the air" during a hop, or "Stopped" after a run ends. The date is the device's medium date.

The wide button changes with the run:

- "Start a run" begins a run when none is open.
- "Hop" starts a hop when the bright snow is close enough. The figure travels to that cell and the landing is counted when the hop finishes. Tapping the snow while perched does the same thing.
- "Wait" is shown and cannot be tapped when the bright snow is still too far.
- "In the air" is shown and cannot be tapped during a hop. Tapping a snow cell while airborne lands on that cell immediately. Tapping empty space counts as an extra tap and does not change the landing.
- "Start again" begins a new run after one has stopped.

A clean landing plays a short creak and a soft haptic when those switches are on. If motion is reduced, the hop does not arc; the figure fades and the landing is counted at once. Falling snow also stays still when motion is reduced.

### Depth
The sheet title is "Depth". "Close" dismisses it. If nothing has been saved and the current depth is still 0, the sheet is the empty state "Fresh snow is waiting", described under Behaviours.

Otherwise it shows "Best depth", the number, and "Columns crossed on the deepest run." "Recent runs" is a bar for each saved run, labeled with that run's depth. "Clean landings" is a percentage, with "Share of hops that found untouched snow." If there are no hops to compare, the percentage reads "unknown".

"See crossings" opens Crossings. "See milestones" opens Milestones.

If saved data could not be read, a note appears with "Try again": "Recovered the last saved yard." or "The yard file was unreadable. Started a fresh ledger." The same notes can appear on Crossings, Milestones, and Controls.

### Crossings
The title is "Crossings". It can be opened from Depth. A large number is the count of saved runs, with the caption "Saved runs". Each row shows the run's date, its depth, how it ended, and "Clean landings" plus that run's percentage.

An ended run says "Ended on a ridge" or "Ended on packed snow". A row with no ending says "Still open". If there are no saved runs, the empty state appears instead of the list.

### Milestones
The title is "Milestones". "Next mark" shows the next of 4, 8, 12, and 16 that the best depth has not reached, plus "N of M so far". The note reads "Hop only while the snow is bright and untouched. Packed snow ends the run. A second tap in the air does nothing."

Four rows show 4, 8, 12, and 16. A reached mark says "Already reached" and is named "Reached". A mark still above the best depth says "Still ahead" and is named "Ahead".

### Controls
The sheet title is "Controls". "Close" dismisses it. "Creak" and "Haptics" are switches, both on until changed. "Snow density" is a choice of "Light", "Steady", or "Heavy". "Steady" is the starting choice.

"Support" contains "Contact support" and the line "Opens the support page in your browser." The button opens that page in the browser.

"Delete saved runs" asks "Delete every saved run?" with the message "The depth history leaves this device." Confirming uses "Delete saved runs". "Cancel" leaves the history in place. After a delete, the snow field says "Saved runs are gone. Start a run when you want fresh snow." If the old history cannot be cleared, Controls can show "The old yard file could not be removed." with "Try again". If a run cannot be written, the note is "The yard could not be saved. This run is still here."

## Features
- One-tap hop onto bright untouched snow, with depth counted per clean landing.
- Snow cells marked "Fresh", "Packed", and "Ridge".
- A run ends on packed snow or a ridge, then "Start again" begins another.
- "Depth", "Best", and the phase line "Clear", "Perched", "In the air", or "Stopped".
- "Records" with "Best depth", "Recent runs", and "Clean landings".
- "Crossings" listing each saved run, its date, depth, and ending.
- "Milestones" at 4, 8, 12, and 16, with "Next mark", "Already reached", and "Still ahead".
- "Creak", "Haptics", and "Snow density" of "Light", "Steady", or "Heavy".
- "Contact support".
- "Delete saved runs".

## Behaviours that can look like bugs
- "Wait" cannot be tapped. The status says "Too soon. Wait until the bright snow is close." Hop again only when the button reads "Hop" and the status says "Bright snow is ready. Tap Hop."
- "In the air" cannot be tapped. The status says "Still in the air. That extra tap does nothing." Wait for the hop to finish, or tap a snow cell to land.
- Landing on "Packed" snow or a "Ridge" stops the run. The status says "That snow did not hold. Depth stays where it was." The phase reads "Stopped". Use "Start again".
- "That landing did not count." leaves the depth unchanged. The next hop still needs bright snow that is close.
- Before any saved run, and while the current depth is 0, Depth shows "Fresh snow is waiting" and "Start a run and hop the bright snow before it packs." The picture is named "Folded cloth waiting to be used". "Start a run" leaves the sheet and starts a run. Crossings shows the same empty state when it has no saved runs. "See crossings" and "See milestones" are not on that empty Depth screen.
- "Clean landings" reads "unknown" until a run has at least one hop.
- After 16 is reached, "Next mark" stays at 20 and reads "16 of 20 so far", then higher best depths against that same 20. The four rows remain 4, 8, 12, and 16, all "Already reached".
- Onboarding cannot be skipped. "Next" only moves one page. "Continue" is only on the last page.
- Deleting saved runs does not show the intro again.

## Starter content and resume
None on a normal install. The field starts empty until "Continue" or "Start a run".

An unfinished run is kept. Leaving the app and coming back shows the same depth, phase, and snow. A stopped run stays on screen until "Start again". "Delete saved runs" clears both the history and the open run.

## Permissions
None.

## Absent
Login or accounts, in-app purchase, ads, analytics, user-generated content, an account deletion flow, and an App Tracking Transparency prompt are all absent. "Delete saved runs" clears runs on this device. It is not an account.

## Data and support
Runs, the best depth, and the choices for "Creak", "Haptics", and "Snow density" stay on this device. "Contact support" is the only control that leaves the app. It opens the support page in the browser. The confirmation for deletion says "The depth history leaves this device."

## Scanning and health
None.

## Platform
Copy does not change by region. Dates use the device's medium date style. The interface is always dark.

It runs on iPhone and iPad. iPhone uses portrait and both landscapes. iPad also uses upside-down portrait. It stays full screen. The minimum system version is iOS 17.0. The name on the Home Screen is "TigerYard".

## Category
Casual.# TigerYard
## What it is
TigerYard is a one-tap hop across a winter field. You move forward only onto bright, untouched snow, and each clean landing adds depth. It is for someone who wants a short, quiet run and a record of how far they got.

## Launch and onboarding
A cold launch shows a full-screen splash with placeholder blocks. After a brief moment a spinner appears. VoiceOver names this moment "Loading the snow". There is no other visible title on that screen.

The first time the app is opened, three pages follow. A counter reads "1 of 3", then "2 of 3", then "3 of 3".

1. "One tap on fresh snow". "A quiet hop across a winter field. You move forward, and the snow you leave packs behind you." The button is "Next".
2. "Hop while it is bright". "The bright cell is the only one that holds. Tap once and the landing does the rest." The button is "Next".
3. "Keep the chain going". "Each clean landing adds depth. Packed snow or a ridge ends the run." The button is "Continue".

"Continue" leaves the intro and opens the snow field with a run already started. The status reads "Bright snow is ready. Tap Hop." Later launches skip the three pages and return to the snow field, including any run that was still open.

## Screens
### Snow field
This is the home screen. It has no navigation title. A winter lane fills the background. Snow cells are labeled "Fresh", "Packed", or "Ridge". The cell that can be landed on is drawn brighter than the others. A small figure stands on the lane. Falling snow follows the density chosen in Controls.

The top bar shows the caption "Depth" and the current depth as a number. Under that, a status line changes with the run:

- "The snow is clear. Start a run."
- "Bright snow is ready. Tap Hop."
- "In the air. The bright snow is the landing."
- "Still in the air. That extra tap does nothing."
- "Too soon. Wait until the bright snow is close."
- "Nothing is on the snow yet. Start a run."
- "Clean landing. Tap Hop when the next bright snow is close."
- "That landing did not count."
- "That snow did not hold. Depth stays where it was."
- "The run is ready."
- "Saved runs are gone. Start a run when you want fresh snow."

"Records" opens the Depth sheet. A gear button, named "Controls" for VoiceOver, opens the Controls sheet.

The bottom bar shows "Best" plus the best depth, then a phase and the day's date, separated by a middle dot. The phase is "Clear" when no run is open, "Perched" while waiting, "In the air" during a hop, or "Stopped" after a run ends. The date is the device's medium date.

The wide button changes with the run:

- "Start a run" begins a run when none is open.
- "Hop" starts a hop when the bright snow is close enough. The figure travels to that cell and the landing is counted when the hop finishes. Tapping the snow while perched does the same thing.
- "Wait" is shown and cannot be tapped when the bright snow is still too far.
- "In the air" is shown and cannot be tapped during a hop. Tapping a snow cell while airborne lands on that cell immediately. Tapping empty space counts as an extra tap and does not change the landing.
- "Start again" begins a new run after one has stopped.

A clean landing plays a short creak and a soft haptic when those switches are on. If motion is reduced, the hop does not arc; the figure fades and the landing is counted at once. Falling snow also stays still when motion is reduced.

### Depth
The sheet title is "Depth". "Close" dismisses it. If nothing has been saved and the current depth is still 0, the sheet is the empty state "Fresh snow is waiting", described under Behaviours.

Otherwise it shows "Best depth", the number, and "Columns crossed on the deepest run." "Recent runs" is a bar for each saved run, labeled with that run's depth. "Clean landings" is a percentage, with "Share of hops that found untouched snow." If there are no hops to compare, the percentage reads "unknown".

"See crossings" opens Crossings. "See milestones" opens Milestones.

If saved data could not be read, a note appears with "Try again": "Recovered the last saved yard." or "The yard file was unreadable. Started a fresh ledger." The same notes can appear on Crossings, Milestones, and Controls.

### Crossings
The title is "Crossings". It can be opened from Depth. A large number is the count of saved runs, with the caption "Saved runs". Each row shows the run's date, its depth, how it ended, and "Clean landings" plus that run's percentage.

An ended run says "Ended on a ridge" or "Ended on packed snow". A row with no ending says "Still open". If there are no saved runs, the empty state appears instead of the list.

### Milestones
The title is "Milestones". "Next mark" shows the next of 4, 8, 12, and 16 that the best depth has not reached, plus "N of M so far". The note reads "Hop only while the snow is bright and untouched. Packed snow ends the run. A second tap in the air does nothing."

Four rows show 4, 8, 12, and 16. A reached mark says "Already reached" and is named "Reached". A mark still above the best depth says "Still ahead" and is named "Ahead".

### Controls
The sheet title is "Controls". "Close" dismisses it. "Creak" and "Haptics" are switches, both on until changed. "Snow density" is a choice of "Light", "Steady", or "Heavy". "Steady" is the starting choice.

"Support" contains "Contact support" and the line "Opens the support page in your browser." The button opens that page in the browser.

"Delete saved runs" asks "Delete every saved run?" with the message "The depth history leaves this device." Confirming uses "Delete saved runs". "Cancel" leaves the history in place. After a delete, the snow field says "Saved runs are gone. Start a run when you want fresh snow." If the old history cannot be cleared, Controls can show "The old yard file could not be removed." with "Try again". If a run cannot be written, the note is "The yard could not be saved. This run is still here."

## Features
- One-tap hop onto bright untouched snow, with depth counted per clean landing.
- Snow cells marked "Fresh", "Packed", and "Ridge".
- A run ends on packed snow or a ridge, then "Start again" begins another.
- "Depth", "Best", and the phase line "Clear", "Perched", "In the air", or "Stopped".
- "Records" with "Best depth", "Recent runs", and "Clean landings".
- "Crossings" listing each saved run, its date, depth, and ending.
- "Milestones" at 4, 8, 12, and 16, with "Next mark", "Already reached", and "Still ahead".
- "Creak", "Haptics", and "Snow density" of "Light", "Steady", or "Heavy".
- "Contact support".
- "Delete saved runs".

## Behaviours that can look like bugs
- "Wait" cannot be tapped. The status says "Too soon. Wait until the bright snow is close." Hop again only when the button reads "Hop" and the status says "Bright snow is ready. Tap Hop."
- "In the air" cannot be tapped. The status says "Still in the air. That extra tap does nothing." Wait for the hop to finish, or tap a snow cell to land.
- Landing on "Packed" snow or a "Ridge" stops the run. The status says "That snow did not hold. Depth stays where it was." The phase reads "Stopped". Use "Start again".
- "That landing did not count." leaves the depth unchanged. The next hop still needs bright snow that is close.
- Before any saved run, and while the current depth is 0, Depth shows "Fresh snow is waiting" and "Start a run and hop the bright snow before it packs." The picture is named "Folded cloth waiting to be used". "Start a run" leaves the sheet and starts a run. Crossings shows the same empty state when it has no saved runs. "See crossings" and "See milestones" are not on that empty Depth screen.
- "Clean landings" reads "unknown" until a run has at least one hop.
- After 16 is reached, "Next mark" stays at 20 and reads "16 of 20 so far", then higher best depths against that same 20. The four rows remain 4, 8, 12, and 16, all "Already reached".
- Onboarding cannot be skipped. "Next" only moves one page. "Continue" is only on the last page.
- Deleting saved runs does not show the intro again.

## Starter content and resume
None on a normal install. The field starts empty until "Continue" or "Start a run".

An unfinished run is kept. Leaving the app and coming back shows the same depth, phase, and snow. A stopped run stays on screen until "Start again". "Delete saved runs" clears both the history and the open run.

## Permissions
None.

## Absent
Login or accounts, in-app purchase, ads, analytics, user-generated content, an account deletion flow, and an App Tracking Transparency prompt are all absent. "Delete saved runs" clears runs on this device. It is not an account.

## Data and support
Runs, the best depth, and the choices for "Creak", "Haptics", and "Snow density" stay on this device. "Contact support" is the only control that leaves the app. It opens the support page in the browser. The confirmation for deletion says "The depth history leaves this device."

## Scanning and health
None.

## Platform
Copy does not change by region. Dates use the device's medium date style. The interface is always dark.

It runs on iPhone and iPad. iPhone uses portrait and both landscapes. iPad also uses upside-down portrait. It stays full screen. The minimum system version is iOS 17.0. The name on the Home Screen is "TigerYard".

## Category
Casual.# TigerYard
## What it is
TigerYard is a one-tap hop across a winter field. You move forward only onto bright, untouched snow, and each clean landing adds depth. It is for someone who wants a short, quiet run and a record of how far they got.

## Launch and onboarding
A cold launch shows a full-screen splash with placeholder blocks. After a brief moment a spinner appears. VoiceOver names this moment "Loading the snow". There is no other visible title on that screen.

The first time the app is opened, three pages follow. A counter reads "1 of 3", then "2 of 3", then "3 of 3".

1. "One tap on fresh snow". "A quiet hop across a winter field. You move forward, and the snow you leave packs behind you." The button is "Next".
2. "Hop while it is bright". "The bright cell is the only one that holds. Tap once and the landing does the rest." The button is "Next".
3. "Keep the chain going". "Each clean landing adds depth. Packed snow or a ridge ends the run." The button is "Continue".

"Continue" leaves the intro and opens the snow field with a run already started. The status reads "Bright snow is ready. Tap Hop." Later launches skip the three pages and return to the snow field, including any run that was still open.

## Screens
### Snow field
This is the home screen. It has no navigation title. A winter lane fills the background. Snow cells are labeled "Fresh", "Packed", or "Ridge". The cell that can be landed on is drawn brighter than the others. A small figure stands on the lane. Falling snow follows the density chosen in Controls.

The top bar shows the caption "Depth" and the current depth as a number. Under that, a status line changes with the run:

- "The snow is clear. Start a run."
- "Bright snow is ready. Tap Hop."
- "In the air. The bright snow is the landing."
- "Still in the air. That extra tap does nothing."
- "Too soon. Wait until the bright snow is close."
- "Nothing is on the snow yet. Start a run."
- "Clean landing. Tap Hop when the next bright snow is close."
- "That landing did not count."
- "That snow did not hold. Depth stays where it was."
- "The run is ready."
- "Saved runs are gone. Start a run when you want fresh snow."

"Records" opens the Depth sheet. A gear button, named "Controls" for VoiceOver, opens the Controls sheet.

The bottom bar shows "Best" plus the best depth, then a phase and the day's date, separated by a middle dot. The phase is "Clear" when no run is open, "Perched" while waiting, "In the air" during a hop, or "Stopped" after a run ends. The date is the device's medium date.

The wide button changes with the run:

- "Start a run" begins a run when none is open.
- "Hop" starts a hop when the bright snow is close enough. The figure travels to that cell and the landing is counted when the hop finishes. Tapping the snow while perched does the same thing.
- "Wait" is shown and cannot be tapped when the bright snow is still too far.
- "In the air" is shown and cannot be tapped during a hop. Tapping a snow cell while airborne lands on that cell immediately. Tapping empty space counts as an extra tap and does not change the landing.
- "Start again" begins a new run after one has stopped.

A clean landing plays a short creak and a soft haptic when those switches are on. If motion is reduced, the hop does not arc; the figure fades and the landing is counted at once. Falling snow also stays still when motion is reduced.

### Depth
The sheet title is "Depth". "Close" dismisses it. If nothing has been saved and the current depth is still 0, the sheet is the empty state "Fresh snow is waiting", described under Behaviours.

Otherwise it shows "Best depth", the number, and "Columns crossed on the deepest run." "Recent runs" is a bar for each saved run, labeled with that run's depth. "Clean landings" is a percentage, with "Share of hops that found untouched snow." If there are no hops to compare, the percentage reads "unknown".

"See crossings" opens Crossings. "See milestones" opens Milestones.

If saved data could not be read, a note appears with "Try again": "Recovered the last saved yard." or "The yard file was unreadable. Started a fresh ledger." The same notes can appear on Crossings, Milestones, and Controls.

### Crossings
The title is "Crossings". It can be opened from Depth. A large number is the count of saved runs, with the caption "Saved runs". Each row shows the run's date, its depth, how it ended, and "Clean landings" plus that run's percentage.

An ended run says "Ended on a ridge" or "Ended on packed snow". A row with no ending says "Still open". If there are no saved runs, the empty state appears instead of the list.

### Milestones
The title is "Milestones". "Next mark" shows the next of 4, 8, 12, and 16 that the best depth has not reached, plus "N of M so far". The note reads "Hop only while the snow is bright and untouched. Packed snow ends the run. A second tap in the air does nothing."

Four rows show 4, 8, 12, and 16. A reached mark says "Already reached" and is named "Reached". A mark still above the best depth says "Still ahead" and is named "Ahead".

### Controls
The sheet title is "Controls". "Close" dismisses it. "Creak" and "Haptics" are switches, both on until changed. "Snow density" is a choice of "Light", "Steady", or "Heavy". "Steady" is the starting choice.

"Support" contains "Contact support" and the line "Opens the support page in your browser." The button opens that page in the browser.

"Delete saved runs" asks "Delete every saved run?" with the message "The depth history leaves this device." Confirming uses "Delete saved runs". "Cancel" leaves the history in place. After a delete, the snow field says "Saved runs are gone. Start a run when you want fresh snow." If the old history cannot be cleared, Controls can show "The old yard file could not be removed." with "Try again". If a run cannot be written, the note is "The yard could not be saved. This run is still here."

## Features
- One-tap hop onto bright untouched snow, with depth counted per clean landing.
- Snow cells marked "Fresh", "Packed", and "Ridge".
- A run ends on packed snow or a ridge, then "Start again" begins another.
- "Depth", "Best", and the phase line "Clear", "Perched", "In the air", or "Stopped".
- "Records" with "Best depth", "Recent runs", and "Clean landings".
- "Crossings" listing each saved run, its date, depth, and ending.
- "Milestones" at 4, 8, 12, and 16, with "Next mark", "Already reached", and "Still ahead".
- "Creak", "Haptics", and "Snow density" of "Light", "Steady", or "Heavy".
- "Contact support".
- "Delete saved runs".

## Behaviours that can look like bugs
- "Wait" cannot be tapped. The status says "Too soon. Wait until the bright snow is close." Hop again only when the button reads "Hop" and the status says "Bright snow is ready. Tap Hop."
- "In the air" cannot be tapped. The status says "Still in the air. That extra tap does nothing." Wait for the hop to finish, or tap a snow cell to land.
- Landing on "Packed" snow or a "Ridge" stops the run. The status says "That snow did not hold. Depth stays where it was." The phase reads "Stopped". Use "Start again".
- "That landing did not count." leaves the depth unchanged. The next hop still needs bright snow that is close.
- Before any saved run, and while the current depth is 0, Depth shows "Fresh snow is waiting" and "Start a run and hop the bright snow before it packs." The picture is named "Folded cloth waiting to be used". "Start a run" leaves the sheet and starts a run. Crossings shows the same empty state when it has no saved runs. "See crossings" and "See milestones" are not on that empty Depth screen.
- "Clean landings" reads "unknown" until a run has at least one hop.
- After 16 is reached, "Next mark" stays at 20 and reads "16 of 20 so far", then higher best depths against that same 20. The four rows remain 4, 8, 12, and 16, all "Already reached".
- Onboarding cannot be skipped. "Next" only moves one page. "Continue" is only on the last page.
- Deleting saved runs does not show the intro again.

## Starter content and resume
None on a normal install. The field starts empty until "Continue" or "Start a run".

An unfinished run is kept. Leaving the app and coming back shows the same depth, phase, and snow. A stopped run stays on screen until "Start again". "Delete saved runs" clears both the history and the open run.

## Permissions
None.

## Absent
Login or accounts, in-app purchase, ads, analytics, user-generated content, an account deletion flow, and an App Tracking Transparency prompt are all absent. "Delete saved runs" clears runs on this device. It is not an account.

## Data and support
Runs, the best depth, and the choices for "Creak", "Haptics", and "Snow density" stay on this device. "Contact support" is the only control that leaves the app. It opens the support page in the browser. The confirmation for deletion says "The depth history leaves this device."

## Scanning and health
None.

## Platform
Copy does not change by region. Dates use the device's medium date style. The interface is always dark.

It runs on iPhone and iPad. iPhone uses portrait and both landscapes. iPad also uses upside-down portrait. It stays full screen. The minimum system version is iOS 17.0. The name on the Home Screen is "TigerYard".

## Category
Casual.
