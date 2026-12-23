# Settings Pages

A settings page has two shapes. The list is the native list on iOS, tvOS and
macOS. The page is a scroll view of sections for a custom tvOS or macOS page.
Mosaic gives each shape a type, and the rows work in both.

## Pick a shape

Choose at the page. `SettingsList` is the native list on every platform;
`SettingsPage` is the custom page when the app wants the pill rows instead:

```swift
SettingsList {
    SettingsListSection("Playback") {
        SettingsToggle("Include Previews", isOn: $includePreviews)
    }
}
```

```swift
SettingsPage {
    SettingsSection("Playback") {
        SettingsRowButton("Include Previews", value: .fixed(includePreviews ? "On" : "Off")) {
            includePreviews.toggle()
        }
    }
}
```

## The list

`SettingsList` is an inset-grouped `List` on iOS, the grouped list on tvOS and
a grouped `Form` on macOS. `SettingsListSection` is a native `Section`, so the
platform draws the heading and the footer. iOS and tvOS paint the rows with the
palette's `cardFill` and `cardBorder`.

On macOS, choose between the system form and the palette rows with
`.settingsStyle(_:)`. The system style keeps the grouped form's spacing and row
fill. The themed style uses an inset `List` so the rows paint `cardFill` and
`cardBorder`, with row heights and section gaps from `.settingsMetrics(_:)`:

```swift
SettingsList {
    SettingsListSection("Playback") {
        SettingsToggle("Include Previews", isOn: $includePreviews)
    }
}
.settingsStyle(.themed)
.settingsMetrics(.roomy)
```

```swift
SettingsList {
    SettingsListSection("Playback") {
        SettingsToggle("Include Previews", isOn: $includePreviews)
        SettingsChoice("Quality", options: Quality.allCases, selection: $quality) { $0.title }
        SettingsLink("Servers", value: .servers, detail: serverSummary)
        SettingsAction("Clear Cache", detail: cacheSize) { clearCache() }
    } footer: {
        Text("Previews play a frame from the next scene.")
    }
}
```

- `SettingsToggle` puts a note under the title when the switch cannot
  move yet.
- `SettingsChoice` puts the choices on a segmented control under the
  title on iOS, flips two choices in place on tvOS and uses a menu picker on
  macOS. Keep each label to a word or two.
- `SettingsLink` pushes a value the host registers as a navigation
  destination on iOS. On tvOS and macOS it calls the action the app supplies.
- `SettingsAction` runs an action without leaving the page. Use
  `.prominent` for the one action the page exists to run, and `.destructive`
  for one that removes something. On macOS it is a push button in the row:
  `subject` labels the row and `button` is the verb, as in
  `SettingsAction("Clear Cache", subject: "Cache", button: "Clear…")`. The
  tone doesn't color a Mac button.
- `SettingsText` is a tvOS text field row, with a keyboard for text, a
  URL, a number or a secret. Pass a `prompt` for a hint while the field is
  empty, such as "Optional" or an example. Don't repeat the title in it.

Every row has a `verbatim:` form for a name that is not a localization key,
such as a server type or a product.

## The tvOS and macOS page

``SettingsPage`` is a vertical scroll view of sections. ``SettingsSection``
gives each group a label, the page's spacing and an optional footer.
``SettingsRowButton`` is the row on tvOS. On macOS, a system-style page is a
grouped `Form` and each section is its `Section`; a themed page keeps the
scroll view and the section is a plain stack. Every row gets the native macOS
height from its container.

On macOS ``SettingsList`` is also a good home for the shared rows. In
`.system` style it is a grouped `Form`, which draws the heading, footer and
spacing; a grouped `Form` ignores `.listRowBackground` and
`.listRowSeparatorTint`, so the rows keep the system row fill. In `.themed`
style it is an inset `List` that paints the palette rows.

```swift
SettingsPage {
    SettingsSection("Playback") {
        SettingsRowButton(
            "Include Previews",
            symbol: .eye,
            synopsis: "Show a frame from the next scene.",
            value: .fixed(includePreviews ? "On" : "Off"),
        ) {
            includePreviews.toggle()
        }

        SettingsRowButton(
            "Quality",
            value: .adjustable(full: quality.longTitle, abbreviated: quality.shortTitle),
            chevron: true,
        ) {
            chooseQuality()
        }
    }
}
```

``SettingsRowButton`` has room for an icon, a synopsis, a badge, a value and a
status. `Status.warning` paints the value in the warning color. `Density.compact`
drops the minimum height and insets the label, for a flat list of rows.

On a narrow screen the icon is dropped before the title is squeezed. Pass
`keepsSymbol: true` only when the icon matters.

``SettingsSection`` also takes a footer for a line under the rows:

```swift
SettingsSection("Cache") {
    clearImageCacheButton
} footer: {
    Text("Clearing the cache doesn't remove downloaded scenes.")
}
```

## Info, link, toggle and choice rows

``SettingsInfo`` is a read-only row. Use it for a value, a short table or a
sentence with no action. On tvOS it still takes focus, so the page scrolls.

``SettingsLink`` opens another page. On iOS it is a `NavigationLink`, so
the host registers the destination. On macOS and tvOS it calls the `action`
the app supplies, which lets a split-view settings page push onto its own
path. Do not put a `NavigationLink` in a macOS detail column: it resolves
against the column's shared stack and back goes somewhere else.

```swift
SettingsLink("Servers", value: .servers, detail: serverSummary) { value in
    path.append(value)
}
```

``SettingsToggle`` is a real `Toggle` on iOS and macOS. tvOS flips a
``SettingsRowButton`` instead, because a row there belongs to the focus
engine. ``SettingsChoice`` is a menu `Picker` on iOS and macOS, and advances
the same button through its choices on tvOS.

When the list is longer than the inline limit, pass `pageThreshold` and
`onPage` to the row. The app pushes a ``SettingsChoicePage``:

```swift
SettingsChoice(
    "Quality",
    options: qualities,
    selection: $quality,
    label: \.title,
    pageThreshold: 4,
) {
    path.append(.quality)
}

SettingsChoicePage(options: qualities, selection: quality, label: \.title) { new in
    quality = new
    path.removeLast()
}
```

The page draws the rows and reports the pick. The app owns the push and the
dismissal. `SettingsChoice` on iOS takes the same hook.

The rows take a `SettingsRowButton.Density`. Use `.compact` in a card and
`.regular` in a native list or form.

``SettingsAction`` with the `.destructive` tone runs an action that removes something. The title
uses the system red, and the confirmation that stops the action stays in the
app. On macOS it is a plain button row, so the whole row presses and the
system draws the row's background.

## Cards and tables

Some settings content is not a row:

- ``SettingsCard`` wraps anything in the card surface. Pass `interactive: true`
  when the card is tappable, so it gets the glass fill on iOS 26 and later, and
  a tinted material on iOS 18 through 25.
- ``SettingsToggleBar`` is a whole card that switches on and off, with a
  checkmark at the trailing edge.
- ``SettingsTableBuilder`` builds a small table of labels and values inside a
  card.
- ``SettingsIntroText`` is the paragraph at the top of a page.
- ``SettingsMenu`` stacks rows with the menu gap.

```swift
let table = SettingsTableBuilder()
table.addRow("Version", "1.11.0")
table.addRow("Build", "1204", symbol: .hammer)

SettingsCard {
    table.build()
}
```

## Keep the page in its column

On iOS, `SettingsList` and ``SettingsPage`` already keep their content in the
settings column. A custom page can use `.mosaicSettingsContentInsetPadding()`.
On macOS it adds a small horizontal inset, and on tvOS it does nothing.

## Where to go next

- <doc:layout> explains the device and container values these pages read.
- <doc:buttons> covers the semantic roles used by the action rows.
- ``SettingsRowButton`` and ``SettingsPage`` are the two types to read next.
