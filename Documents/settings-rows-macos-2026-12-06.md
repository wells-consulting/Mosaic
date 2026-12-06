# Settings rows on the Mac — 2026-12-06

The macOS spike ran in Solstation, the only native Mac app here. Xcode 27.2 on macOS 27.2.1, a split view with the settings detail column, light and dark, with a push, a pop, a second push and a second pop.

The target is a grouped `Form` with native `Section`s, or a `List` detail page. The landing page stays a `ScrollView` of cards: a `List` there keeps its click highlight over the whole `GroupBox` after a pop (FB13310835).

## What the rows need

**Info.** `SettingsInfoRow` is plain content with a leading frame. It needs no macOS branch beyond that. In a form or list the container supplies the row height and the separator. In a card of the app's own it is shorter than a `SettingsRowButton`, so the card supplies its own padding when the rows must line up.

**Destructive.** `SettingsDestructiveRow` is a plain `Button(role: .destructive)` with a trailing detail. On macOS it must not take a button style: the form or list draws the row, the whole row presses, the title is red and the detail is secondary. Disabling it dims the row. A confirmation stays in the app.

**Section.** The 1.16 macOS branch wrapped `SettingsSection`'s rows in `List` inside the page's `ScrollView`. In a grouped `Form` the whole group collapsed to zero height: the two rows vanished, the heading and the footer stayed. A `List` inside a scrolling page has no height of its own, and `.listStyle(.sidebar)` is a navigation style. `SettingsSection` is a plain stack on macOS. The footer sits after the rows with a small top gap. A native `Form` `Section` footer is the alternative: it sits at the section's leading edge, in the helper type, under the rows.

**Link.** `SettingsLinkRow` cannot own a `NavigationLink` on macOS. A link in the split view's detail column resolves against the column's stack, which every tab shares, so back goes to whatever the column showed before. The row takes an app-supplied action and pushes the app's own path. iOS can keep the `NavigationLink` in a native list; a compact row in a card uses the action on every platform and draws its own chevron.

**Toggle.** `SettingsToggleRow` is a real `Toggle` with `.switch` on macOS. It is one row, the label leading and the switch trailing, and it flips in place. Do not reuse the tvOS pill flip on the Mac: a button that changes a value is not what System Settings does.

**Choice.** `SettingsChoiceRow` is a native `Picker` with `.menu` and hidden labels on macOS. It keeps the row on one line and the menu comes out of the trailing value, the same shape Solstation already used by hand. A list too long for a menu belongs on a page the app pushes. tvOS remains a `SettingsRowButton` that advances through the choices.

## What stayed in the app

Solstation kept its page, its `NavigationPath`, its focus restoration, `SettingsTab` and `SettingsDestination`. The spike added no router to Mosaic and copied no app wrapper into it. The landing page is still a `ScrollView`, the detail pages are still `List`s, and every push still goes through the app's path.
