## 0.6.39

Two options for a banner, and two fixes: a figure on a stat tile keeps its number whole, and a phone says a field's
error with no message under it. Screens look as in 0.6.38, apart from stat rows whose figures broke, stat rows with a
long label at the largest text sizes, and words that didn't fit with the phone's Bold Text setting on.

### Added

- `SheenBannerFill.alert`: a `SheenActionBanner` as a muted note in its tone, such as a code that isn't valid: the tone
  at 12 % over the surface, opaque and flat, with the muted note's corners, space and text sizes.
  `SheenBannerFill.tinted` stays the smaller note at 16 %. A `switch` over `SheenBannerFill` with no default needs a case
  for it.
- `SheenActionBanner.iconColor` and `SheenBannerIconColor`: the glyph in the banner's tone (the default) or in the text
  colour, for a note whose words carry its meaning, such as a code that was applied. A toned ground keeps its tone.

### Fixed

- `SheenStatRow`: a figure no longer breaks inside a number ("12,756.9 / 4" on one of three tiles at the usual text
  size, "12, / 756.94" at twice the size before). Where a tile would be narrower than the longest word of its value,
  fewer tiles go to a line, down to one. At the largest text sizes the label's words count too, so a row with a long
  label can go from two tiles to a line to one, even where no figure broke. The row answers intrinsic sizes at every text
  size, so an `IntrinsicHeight` or a table column can hold it at the largest ones as well, where it threw before.
- With the phone's Bold Text setting on, the parts that measure their words before they place them measure them in bold,
  as they draw: `SheenStatRow`, `SheenKeyValueCard`, `SheenSectionLabel`, `SheenTimeline` and an enlarged
  `SheenListRow`'s value. Before, a word measured in regular type could break beside another part.
- `SheenErrorLine.none`: a phone's screen reader says the error as it appears and each time it changes. The error was
  only the live field's hint, and iOS and Android announce a live node by its label: VoiceOver said the field's label
  instead of the error, and TalkBack said nothing when one error replaced another. The error is now a live node of its
  own after the field, with no room on the screen, as `SheenErrorLine.under`'s message is. The node around the field,
  which has its label, keeps the error as its hint and an invalid value, which only the web reads; the text input inside
  it has neither, as before.

## 0.6.38

A star input and three new options. Screens look as in 0.6.37.

### Added

- `SheenStarInput`: stars to tap for a rating. It draws `max` (5 by default) filled stars of `size` (40) points,
  8 apart and centred, the first `value` in the rating colour and the rest in the track colour, the first at the
  start of the text direction. Each star lays out in a 44-point tap area and reads as a radio button named by
  `starLabel`; a tap picks it with a light haptic. With `onChanged` null the stars dim and read disabled, and inside a
  `SheenSkeletonScope` they keep their shape in the track colour. `SheenStarRating` still draws a rating that no one
  edits.
- `SheenControlSize.star`: 40, the side of a star in a `SheenStarInput`.
- `SheenToast.show(ground:)` and `SheenToastGround`. `SheenToastGround.sheet` lays the toast on the opaque sheet
  colour, white in light and #10141B in dark, with no blur and a shadow 10 down with a 30 blur in the new
  `SheenColors.floatShadow` (black at 18 %), as sheen's web toasts draw. `SheenToastGround.glass`, the default, keeps the glass, which reads lighter than the web
  toast in dark. The edge, shape and size stay the same.
- `SheenCard.ring`: a 2-point ring of a tone's colour inside the card's edge and round its corners, such as
  `SheenTone.danger` round a card that says a list failed to load. It takes no room from the padding. Null, the
  default, draws none.
- `SheenRadius.message`: 18, the corners of such a card and of a toast across the page (`SheenToastWidth.fill`).
- `SheenTileRow.leadingShape`, as `SheenListRow.leadingShape` in 0.6.37: `BoxShape.circle` gives a round leading
  widget, such as an avatar, a round block of its own size while it loads inside a `SheenSkeletonScope`.

## 0.6.37

One new option. Screens look as in 0.6.36.

### Added

- `SheenListRow.leadingShape`: the shape a `leading` widget takes while it loads inside a `SheenSkeletonScope`.
  `BoxShape.circle` gives a round avatar a round block of its own size; `BoxShape.rectangle`, the default, keeps the
  block with 7-point corners every leading widget had, so a round avatar loaded as a rounded square. Outside a scope
  it changes nothing.

## 0.6.36

Three layouts that broke at the largest text sizes. At the usual text size screens look as in 0.6.35, except a
`SheenListRow` too narrow for its tile, value and chevron, which now puts the tile above where it overflowed.

### Fixed

- `SheenPage`: the title that fades into the bar once the page scrolls stays at the system text size, as
  `SheenToolbarTitle` and UIKit's bars keep theirs. At larger text sizes it grew with the text, and at the largest it
  stood about 66 points tall in the 44-point bar, over the rows under the scroll edge. Screen readers already skip it:
  it repeats the large title.
- `SheenListRow` with a leading tile, an inline value and a chevron: a row too narrow for all three side by side (about
  120 points) puts the tile above, where it overflowed by a few points. Wider rows lay out as before.
- `SheenTextField`: at a larger text size, a hint longer than the box wraps whole and the box grows with it. A one-line
  field cut its hint with an ellipsis ("e.g. my fath…"). Once text is typed the box sizes to the text, as in 0.6.35.
  At the usual size the hint keeps the field's lines.

## 0.6.35

Looks that sheen's web pages draw and the Flutter widgets drew another way: a filled van for map pins, a flat danger
button, a banner's capsule beside its words, comfortable rows at the web row's height, flat lists, a 15-point bar
title, a red ring without a message under the field, and skeleton lines that stand apart. Each new look is an option.
Two defaults change, listed under Changed: comfortable rows and the skeletons of stacked lines. Apart from those,
screens look as in 0.6.34.

### Changed

- `SheenRowDensity.comfortable`: the title and the value set on the web row's line of 1.5 (`.sheen-list-row`), where
  they took the type's 1.3. Each title line is 4 taller, and rows grow with it: a one-line row from 52 to 54 high (the
  52 floor holds it to 2), a row with a subtitle from 67 to 71, a two-line title from 72 to 80, a two-line title with a
  subtitle from 89 to 97. At larger text sizes each line keeps the 3.4 points of room the 1.5 adds at the usual size,
  and no more. Compact and medium rows keep their sizes. An app's goldens with comfortable rows move by these heights.
- Skeletons of stacked lines: a `SheenListRow` with a subtitle (and so a `SheenChoiceGroup` of choices with details)
  and a `SheenActionBanner` with a title and a message paint the two lines as inset line blocks
  (`SheenSkeletonLineShape`) with the ground between them, where the two blocks touched. A one-line row keeps its
  block. A banner's capsule action with no `onAction` yet keeps the skeleton's full strength, where it dimmed to 40 %.
  An app's goldens of such loading screens move.

### Added

- `SheenIcons.vanFill`: a filled van on the stroke van's wheels, for map pins and badges.
  `renderSheenPlacePin(icon: SheenIcons.van)` draws it; before, the pin was an empty disc, and debug builds asserted
  "Unknown sheen icon". A tab named `SheenIcons.van` keeps its outline, idle and selected, as in 0.6.34; name
  `SheenIcons.vanFill` to fill it.
- `SheenPrimaryVariant.flat` and `SheenGlassStyle.solid`: a flat capsule of the fill with no sheen, rim or shadow, and
  a 16-point label. With `SheenTone.danger` it is the plain red of a web page's danger button. `showSheenConfirmSheet`
  and `SheenConfirmSheetBody` take `primaryVariant`; `SheenActionBar` and `SheenStatusScreen` set a flat action 48
  high, as a satin one.
- `SheenActionBanner.actionPlacement`: `SheenBannerActionPlacement.end` sets the capsule action at the end, beside the
  text and centred on it, as the web alert sets a small button. When the capsule would take more than half of what it
  and the text share, as at large text sizes, it goes under the text, at the end. `under`, the default, keeps 0.6.34's
  layout; a link action stays at the end either way.
- `SheenCardShadow` on `SheenCard.shadow`, `SheenListGroup.shadow` and `SheenChoiceGroup.shadow`: `none` lays the card
  flat, as sheen's web pages set a grouped list. `soft`, the default, keeps the card's shadow in light.
- `SheenBarTitleSize` on `SheenToolbarTitle.size` and `SheenPage.barTitleSize`: `subhead` sets a one-line bar title at
  15 points, semibold, on a line of 1.2: the size of a title over a detail, and of the web's bar title. `headline`,
  the default, keeps 17.
- `SheenErrorLine` on `SheenTextField.errorLine` and `SheenPasswordField.errorLine`: `none` rings the field red for its
  `error` and leaves out the message under it, for a screen that gives the reason elsewhere, such as in an alert. The
  field keeps its size. A screen reader still hears the error: the field says its label with the error as its hint and
  an invalid value, as the error appears. `under`, the default, keeps the message.

## 0.6.34

Buttons, list rows and their values keep their words whole and uncut when the reader enlarges their text. At the
usual text size they lay out as in 0.6.33.

### Fixed

- `SheenPrimaryButton` and `SheenSecondaryButton`: once the text is scaled above 1.0, the label takes as many lines as
  it needs, broken between words (inside a word only when the word is wider than the button), centred, and the
  button grows into a rounded box around it. It no longer ends in an ellipsis at large text sizes ("Notify me …",
  "Use anoth…" before). This holds for `SheenLabelLines.one` and `.two` alike; at the usual size they keep their one
  line and two lines, and their ellipsis.
- `SheenListRow` with its trailing widget inline (the default): once the text is scaled above 1.0, when the line
  beside the glyph tile or leading widget can't hold the longest word of the title or subtitle together with the
  value, trailing widget or chevron that end it, the tile goes above the text, at the start, and the text takes the
  row's whole width ("Notificati / ons" and "Addresse / s" on an account page before). A word wider than the whole
  row still breaks, at the reader's text size. At the usual size the tile stays beside, however narrow the row.
- `SheenListRow.value`: once the text is scaled above 1.0, a value wider than its share of the row goes under the
  title at the text's width and wraps between words, so it is never cut ("Engli…" before). At the usual size it keeps
  its 45 % share and its one line, as before.

### Added

- `SheenLeadBeside`: a lead, such as an avatar, beside its child, or above it when the child's least width (for a
  text, its longest word) would not fit beside it; its baseline is the child's. The same measured rule the list rows
  follow, for layouts of an app's own, such as a profile card.

## 0.6.33

Rows with a glyph keep long words whole at the largest text sizes. Where the words already fit beside the glyph,
nothing moves.

### Fixed

- `SheenListRow` and `SheenTileRow` with `SheenTrailingWrap.wrap`: when the title's longest word would not fit beside
  the leading glyph, the glyph goes on a line of its own above the text, at the start, and the text takes the row's
  whole width ("Mastercar / d" and "Profession / als" before). The decision comes from the measured word, not a text
  size threshold; the trailing widget still goes beside or under the text as in 0.6.32. A word wider than the whole row
  still breaks, at the reader's text size.
- `SheenKeyValueCard`: a long label no longer runs into a short value. The shorter of the two keeps its line and the
  other wraps beside it ("Free trainings left" against "1" at the largest Arabic text before).
- `SheenTileRow` in a `SheenSkeletonScope`: the caption, title and subtitle paint as three blocks with space between
  them instead of one merged block. The lines keep their boxes, so nothing moves when the content arrives.

### Added

- `SheenSkeletonLineShape`: a `SheenSkeletonBlock` shape for lines stacked with no space between them; it paints the
  block inset from the top and bottom of the line's box.

## 0.6.32

Rows, choices and chips keep their words whole at the largest text sizes. Where everything already fit, nothing moves.

### Fixed

- `SheenListRow` and `SheenTileRow` with `SheenTrailingWrap.wrap`: the trailing widget moves under the row when the text
  beside it would get less than 5.5 times the text size or less than its longest word. Before, on a wide phone at the
  largest text, a check box stayed beside "Company and conversation" and the word broke ("conver / sation"). A word
  wider than the whole row still breaks, at the reader's text size: the text is never scaled down.
- `SheenChoiceGroup`: a choice's check goes under its words when they would not fit beside it ("Masterca / rd").
- `SheenChip`: a label given less width than it needs wraps onto more lines inside the capsule, which grows, instead of
  ending in an ellipsis ("Windows (insi…").
- `SheenChipRow` with `SheenChipLayout.grid`: the grid's baseline is its first cell's, so a row aligned by baseline
  places it right.

### Tests

- Rendered lines in real fonts at the largest text: rows, choices, wrapping chips, a one-word status pill and an Arabic
  date.

## 0.6.31

The chip grid holds at the largest text sizes. Where every chip already fit its cell, nothing moves.

### Fixed

- `SheenChipRow` with `SheenChipLayout.grid`: the grid never takes more cells across than its widest chip fits, down to
  one a row, so every label shows in full. Before, at the largest text sizes, times were cut in their cells ("10:…").
  The grid is now one render object, so it still answers a parent that asks its intrinsic size.

## 0.6.30

A toast can keep the page's content clear of it. A toast shown as before lies over the page as before.

### Added

- `SheenToast.show`'s `content` (`SheenToastContent`). With `clear`, the `SheenPage` the toast was shown from starts
  its content 16 points (`SheenSpace.l`) under the toast's bottom edge while the toast shows, and moves it back when
  the toast closes. The content moves as the toast comes in, on `SheenMotion.easeOut` over
  `SheenMotion.snappySettle`, or in one step with Reduce Motion. Only content at the top moves: a page scrolled
  down, or one with a focused text field, keeps what shows where it is and shows the room once scrolled back up. A
  page still sliding in measures the toast again when its transition ends. Pages of other routes stay where they
  are. Use it for a toast about the page's first block, such as a card-declined toast over an alert: with `under`,
  the default, the toast lies over the block, and a toast shorter than the block cuts a line of it in half.

## 0.6.29

Two more layouts hold at the largest text sizes. At the default size and smaller nothing moves.

### Fixed

- `SheenKeyValueCard`: in the tight and price looks a value's longest word is measured in the semibold weight it is
  drawn in. Before, a value could take the line beside its label by the regular weight's width and then break inside a
  word ("AED 7.1 / 6").
- `SheenTimeline`: a step's time goes under its label and detail line, at the end, when their longest word would not
  fit beside it. Before, the label broke inside its words ("Refun / d app / roved").

## 0.6.28

Test formatting and one analyzer note; no API change.

- `SheenTextField`'s file keeps its note that silences the Material import's deprecation on the import it is for. In
  0.6.27 a new import came between them, so the newest Flutter reported the deprecation and pub.dev scored the
  package 150 of 160.
- One test file is formatted as the lowest supported Flutter (3.41.5) formats it.
- `SheenTextField`'s API page says what 0.6.27 changed: a tap outside lets go of the keyboard, a scrolling drag and a
  tap on the field's own box keep it. llms.txt said so already; now the generated file matches it.

## 0.6.27

Changed lists one default: a text field lets go of its keyboard on a tap outside it. Fixed lists one finding: a tap
in the above look's box missed the field.

### Changed

- `SheenTextField` (and `SheenPasswordField`, which is one) loses focus on a tap outside it, so its keyboard closes.
  Flutter keeps the keyboard up when a finger taps outside a field on a phone, and a number pad or a notes keyboard
  has no key that closes it, so before this a person had no way to put it away on iOS. Only a tap counts: a drag that
  scrolls the form keeps the keyboard up. The whole box is the field: a tap on its margin, on a `leading` prefix such
  as a calling code, or on a trailing button such as the password's eye keeps the focus and the keyboard. A tap on
  another field moves the focus there as before.

### Fixed

- A tap anywhere in a `SheenTextField`'s box focuses it in the above look too, as it already did in the inset look.
  The box is 50 points tall and its value line sits in its middle, so a tap on the strip above or below the value, or
  on a `leading` prefix such as a calling code, did nothing.

## 0.6.26

The largest text sizes (iOS goes to about 3.1 times the default) no longer break words inside: rows and labels make
room by putting a part on a line of its own, and chips grow with their labels. At the default size and smaller nothing
moves, and every new option defaults to the look a widget had before.

- `SheenKeyValueCard`: a row whose value can't keep its longest word beside its label puts the value under the label,
  at the far side, in every look. Before, the label kept its line and the value broke letter by letter ("AE / D / 19 /
  5.0 / 0"). A row that fits keeps its value beside its label, wrapping between words, as before.
- `SheenChip`: a labelled chip grows with its label, keeping the room above and below it, so a label at a larger text
  size no longer clips at the capsule's top and foot. A chip with a glyph alone keeps its size.
- `SheenListRow.trailingWrap` (`SheenTrailingWrap`): `wrap` keeps a trailing widget, such as a switch, at the row's end
  while the text keeps 5.5 times the row's text size beside it, as a `SheenTileRow` does, and moves it under the text,
  at the end, otherwise. `inline` stays the default. It applies to a row with a trailing widget and no value whose
  ends centre on the row.
- `SheenSectionLabel`: a label with an action keeps both on one line while the label's longest word fits beside the
  action; otherwise the action goes under the label, at the end. Before, the label broke inside its words ("TOD / AY").
- `SheenDayCalendar`: a day's figure keeps to one line and shrinks to fit its cell. Before, at the largest size a
  two-digit day broke into two lines and its cell showed one digit.
- `SheenEmptyState`: the action's 280-point width grows with a larger text size, up to the page's width, so a label
  that takes two lines at a larger size no longer ends in an ellipsis. At the default size and smaller it stays 280.

## 0.6.25

Every new option below defaults to the look a widget had before. Two parts come for a list of choices: a choice you
can't pick, with its reason, and action rows at the end of the group. A list row can leave its chevron off. Changed
lists one default: a focused text field draws no ring. Fixed lists the findings of the 0.6.23 and 0.6.24 reviews.

- `SheenChoice.enabled` and `SheenChoice.reason`: a choice with `enabled` false, such as an address outside the area
  served, draws at `SheenOpacity.disabled` as a `SheenDisabled` does, takes no tap and never shows the check or the
  current card's ring, even as the current value. Its `reason` ("Not covered yet") takes the place of `detail` under
  the title. A screen reader hears a disabled radio button, its reason after its title. In a `SheenChoiceGroup` list
  the row keeps no room for the check, as a disabled radio on sheen's web pages hides its check, and the hairline above
  it dims with it; a tiles card keeps its mark empty. `SheenChoiceList` dims the row and leaves it unticked. Inside a
  `SheenSkeletonScope` the choice draws as the others do.
- `SheenChoiceGroup.actions` (`SheenChoiceAction`): rows after the choices, in the same card, for "Add a new address"
  or "See all 8". Each row has the choices' glyph tile, its title in bold and a chevron in the check's place, and calls
  its own `onTap`, never `onPick`. A screen reader hears a button. Only the `list` look draws them.
- `SheenListRow.chevron` (`SheenRowChevron`): `none` leaves the chevron off a tappable row, so the row ends on its
  text, value or first-line pill, as a list of messages does, and the text takes the chevron's room. `shown` stays the
  default.

### Changed

- `SheenTextField` draws no focus ring and no halo in either look: the caret shows where the typing goes. The `above`
  box keeps its rest look while focused (the shadow card, or the 1-point separator ring with a `fill`); the `inset`
  box keeps its 1-point separator ring, and its label still turns to the accent text colour. An error still draws its
  red ring. Before, focus drew a 2-point accent ring (`above`), or a 1.5-point accent ring with a 4-point halo of the
  accent at 24 % (`inset`).

### Fixed

- `SheenChatBubble` with a `time`: a screen reader's long press reaches the message again. The node that reads the
  text and its time now sits over the gestures, so it carries the long-press action (0.6.24 review, medium).
- `SheenChatBubble` inside a `SheenSkeletonScope` takes no long press, double tap or react tap and says nothing; its
  react button draws as a round block. `SheenSkeletonScope`'s docs now name the bubble and `SheenChoiceGroup`.
- A `round` `SheenChatBubble` answers its intrinsic widths for the share of the width it takes, so in an
  `IntrinsicWidth` its text keeps the lines it takes alone. Before, it wrapped.
- `SheenRollingDigits` with words between its numbers: in a width the text must fill, such as an `Expanded` in
  right-to-left text, each rolling run stays over its words. Before, the runs drew at the start of the box while the
  words sat at its end (0.6.23 review, medium). A run the ellipsis cuts stays drawn in the paragraph without the roll,
  where before it rolled whole over the ellipsis. The text answers its intrinsic sizes, so it can sit in an
  `IntrinsicWidth`, where before it threw.
- `SheenChoiceList` reads each row's label once. Before, a screen reader heard the label and then the row's texts
  again.
- A `tiles` `SheenChoiceGroup` in a box taller than its cards, such as an `Align`, is as tall as its cards. Before, it
  took the box's whole height.

## 0.6.24

Every new option below defaults to the look a widget had before. Two parts come for a chat screen: a round bubble
with its time inside, and a glyph on an action bar's button.

- `SheenChatBubble.look` (`SheenChatBubbleLook`): `round` draws a text bubble with 18-point corners all round and no
  tail, its text in 15 points (`SheenType.subhead`, 1.3 line height), theirs on the surface (`SheenColors.surface`)
  and mine on the accent, at most 80 % of the width the bubble is given. `tail` stays the default.
- `SheenChatBubble.time`: when the message was sent, an 11-point line inside the bubble, 2 under the text and at the
  start of the page's direction. Theirs takes the text colour at 70 %, mine the full colour on the accent. A screen
  reader hears the message and its time as one node. Before, only `footer` showed a line, under the bubble.
- `SheenChatBubble` inside a `SheenSkeletonScope`: the bubble keeps its ground, and its text and time become blocks of
  their own size. Before, it drew as it was.
- `SheenActionBar.actionIcon`: a glyph before the action's label, such as a microphone on "Message", drawn as
  `SheenPrimaryButton.icon` draws it. A spinner takes its place while the bar loads.

## 0.6.23

Every new option below defaults to the look a widget had before. Two parts come for a booking step: a row of days to
pick from and choice cards side by side. A tonal stepper follows, with skeleton shapes for the stepper, the action
bar's figure and the timeline, a label for the steps line and a plain card inset. Changed lists one default: an
action bar sets a figure of words, such as a date and a time, smaller on up to two lines. Fixed lists a rolling
figure that broke Arabic dates and the small fixes of the 0.6.22 review.

- `SheenDateStrip`: a row of days to pick one from. Five days go across, 8 apart, each a tile with 16-point corners
  on the tonal fill (`SheenColors.fillTonalOnMuted`). A tile holds its weekday (12-point semibold) over its number
  (20-point bold, tabular figures), 8 above and 7 below, and an optional short mark under them (`markOf`, 10.5 points
  in `SheenColors.danger`), such as "Full". The `picked` day is inverted, a day off (`isDayOff`) shows at 45 % and
  takes no tap. More than five days scroll sideways and the row opens on the picked day; right-to-left text starts it
  at the right. At large text sizes fewer days go across, so each keeps its words on one line. A screen reader hears
  each day as a button (`dayLabel`, or the weekday, number and mark). Inside a `SheenSkeletonScope` each day is a
  block of its size and corners. The app passes `weekdayLabels`, Monday first, as for `SheenDayCalendar`.
- `SheenChoiceGroup.look` (`SheenChoiceLook`): `tiles` sets each choice on a card of its own, three across with 8
  between them, fewer across once a card would be narrower than six times the 17-point body text at the text scale.
  A card has 20-point corners, a 1-point ring in the separator colour and 14 above, 8 at the sides and 12 below its
  centred content: the leading visual in a 44-point square, the title in 15-point bold and the detail in the caption
  style. A round mark 20 across sits 10 in from the top start. The current card takes a 2-point accent ring and 6 % of
  the accent over its ground, its mark a 6-point ring. The cards of a line are as tall as the tallest. Inside a
  skeleton scope the cards keep their ground, ring and empty mark, and the texts and a glyph circle become blocks.
  `list` stays the default.
- `SheenChoice.leading`: a widget in the place of `icon`, such as a `SheenAvatar`. A tiles card centres it in a square
  `SheenChoiceGroup.tileLeadingSize` (44) across; a list row shows it as `SheenListRow.leading`. A tiles card draws an
  `icon` on a 44-point circle in the accent at 12 %, the glyph 18 points in the accent text colour.
- `SheenStepper.look` (`SheenStepperLook`): `tonal` draws flat 36-point circles on the tonal fill with no glass, 14
  from the value, and sets the value bold in tabular figures, at least two figures wide, as sheen's web stepper does.
  A side that can't step shows at 35 %. `glass` stays the default.
- `SheenStepper` inside a `SheenSkeletonScope`: each circle is a round block, the value a block of its size, and a
  side that can't step isn't dimmed. Before, the stepper drew as it was.
- `SheenActionBar` inside a `SheenSkeletonScope` of its own: the figure and the caption become blocks of their size
  and the action stays as it is, for a total that loads. Before, the scope turned the action into a block and left the
  figure and caption as text. A `SheenPage` still keeps its bottom bar as it is inside the page's scope.
- `SheenTimeline` inside a `SheenSkeletonScope`: every dot takes the track colour with its surface ring, the current
  one too, and the dots and line pulse with the scope. A step's label and detail line are blocks as wide as the text
  column, its time a block of its size. Before, the timeline drew as it was.
- `SheenStepsLine.semanticLabel`: a screen reader hears it for the line as a whole, with the steps under it, such as
  "Booking steps". Null, the default, adds no node.
- `SheenCardInset.regular`: 16 all round, for a plain card of text and controls.
- `SheenRollingDigits.maxLines`: the most lines a text with words between its numbers takes, ending in an ellipsis.
  `SheenRollingDigits.hasWords` tells such a text from a number.

### Changed

- `SheenActionBar` sets a figure with words between its numbers (`SheenRollingDigits.hasWords`), such as "Tue 27 Oct ·
  12:00 PM", in 16-point bold on up to two lines, where it set it in 18 points on one line and scaled it down. The
  booking mockups set a chosen slot so, with the caption under it, and the bar stays 72 high. A figure of one number,
  such as a total, keeps its 18 points on one line. No golden scene draws such a figure.

### Fixed

- `SheenRollingDigits` lays a text with words between its numbers out as one paragraph in the page's direction, so the
  words keep their shaping and their order, and rolls each run of digits ("27", "12:00") over its own place. It used
  to roll every character from the first digit to the last on its own, left to right, which broke the joining of
  Arabic letters and swapped an Arabic date's words. A run the line breaks or the last line cuts changes in place. A
  price or a time rolls digit by digit as before.
- The `SheenListGroup` docs said a value under its text ellipsizes. Since 0.6.22 it wraps onto more lines, so the
  whole value shows at the largest text; the docs now say so, and 0.6.22's changelog missed it.
- `SheenPressable` starts and ends its press feedback in two methods, with no boolean parameter. It behaves as before.
- `SheenAvatar` writes the zero-width non-joiner it reads between Arabic initials as an escape (`\u200C`), and so does
  its test, and `SheenRollingDigits` writes its right-to-left ranges as escapes. A test comment gives the web
  avatar's sizes in words, with no class names from the mockups.

## 0.6.22

Every new option below defaults to the look a widget had before. Changed lists three defaults that now match the
design mockups: a section note's room, the ground under a page's bottom bar and an avatar's initials. Fixed lists a
text field's leading piece that ran past its box at the largest text, a list row's value that a pill squeezed to
nothing, three faults of a held button, initials taken from emoji, and a 0.6.21 entry filed under the wrong heading.

- `SheenStrings.holdInstruction` ("Double-tap and hold to confirm"): how to act on a `SheenPrimaryButton.hold`, as a
  whole sentence. VoiceOver and the web, which have no long-press action, read it as the hint after the button's
  label. TalkBack still reads `SheenStrings.holdHint` ("confirm") with its long-press action. Apps pass their own
  texts, Arabic included.
- `SheenPressable.longPressInstruction`: the same whole sentence for any pressable, read where the platform has no
  long-press action. Null, the default, reads `longPressHint` there, as before.
- `SheenActionBanner.messageColor` (`SheenBannerMessageColor`): the colour of the message under the title.
  `secondary`, the default, keeps the secondary text colour. `text` sets it in the text colour, #101318 in light and
  #F5F6F8 in dark, the title's colour, as sheen's web alert sets its body under a title. Only the colour changes, on
  every fill. A message without a title keeps the text colour either way. The default stays because some pages set
  the detail under a title in the secondary colour, such as an offline note.
- `SheenAvatar.initials` and `SheenAvatarStack.initials` (`SheenInitials`): `SheenInitials.one` shows the first letter
  of the first word ("M" for "Maria Santos"), for the faces of a team in a list or a stack. `SheenAvatar.initialsOf`
  takes the same option. The app still passes only the name, and a screen reader still hears the whole name.
  `SheenInitials.two` stays the default and keeps the two letters of before.
- `SheenAvatarSize.medium` (40): the size a `SheenAvatar` takes by default, now named.
- `SheenScrollEdge.look` (`SheenScrollEdgeLook`): `hard` lays the page background, opaque, from the screen's edge to
  12 points (`SheenScrollEdge.hardFade`) short of the edge's inner end, where it fades to clear, so nothing that
  scrolls under a floating bar shows. An edge no taller than 12 fades over its whole height. `soft` stays the default
  and keeps the fade of before.
- `SheenPage.bottomEdge` picks the look of the edge under the page's bottom bar. The top edge stays soft.

### Changed

- `SheenSectionNote` keeps no room of its own, where it kept 4 at the sides and 8 above. The mockups set a note under
  a group with no margin and no padding: its text starts flush with the cards beside it, and the page's gap between
  blocks sits above it (16 on a page, 12 in a sheet). Every phone mockup that draws such a note sets it so. On a page
  that puts 16 between blocks, a note under a list now starts 16 under it and flush with its edges, where it started
  24 under it and 4 in. An app that places a note right under a block with no gap of its own adds one. It moves the
  goldens that show a note (`patterns_light`, `patterns_dark`, `patterns_rtl`): the note's text moves 4 to the start,
  and the scenario adds an 8 gap above it so its line stays where it was.
- A `SheenPage` with a bottom bar sets it on a hard edge by default: the page background, opaque, from the top of the
  bar down to the screen's end, under a 12-point fade above the bar. Content scrolled under the bar no longer shows
  faintly behind the bar and in the strip below it, such as the day figures of a long month list; the glass of the
  bar still blurs in the rows just above its top edge, along its upper band. Every phone mockup
  with a floating bar ends its content above the bar and draws the bar on the bare background, with no fade.
  `bottomEdge: SheenScrollEdgeLook.soft` keeps the fade of before. Scrolled to its end, the content still stops 24
  above the bar. No golden scene draws a page with a bottom bar; an app's goldens with content under the bar move.
- `SheenAvatar` sets its initials bold (700, was 600) and at the mockups' sizes: 15 points on a medium face (was
  15.2) and 12 on a small one (was 11.4). An xs face keeps its 9, and any other size keeps 0.38 of its size. A
  `SheenAvatarStack`'s faces follow; its count stays as it was. It moves the `details_*` goldens (the avatar stack's
  30-point faces).

### Fixed

- `SheenTextField.leading` moves to a line of its own above the value when it would leave the value less than four
  times the value's text size beside it (68 at the default 17, 211 at text scale 3.1). It sits at the start edge, 8
  over the value, and wraps within the box when it is wider than the box; the value and `trailing` keep the line under
  it, the value taking that line's width less the button. Before, the row gave the piece its own width, so at text
  scale 3.1 a flag and country code ran 62 past the box of a phone field on a 375-point screen, in 0.6.19 as in
  0.6.21. Both looks, right to left, and inside a `SheenSkeletonScope` (the piece a block of its size, the value a
  line, the button hidden in its room). A piece that fits keeps its place beside the value, at the same size and
  position as before; a narrow field with a piece and a trailing button that left the value under 4 em stacks too.
- In a narrow `SheenListGroup`, a `SheenRowTrailingAlign.firstLine` row whose value and trailing widget don't both
  fit the text's width gives each a line, the trailing widget 5 under the value, as the mockups set them in a narrow
  list. The value shows whole, over more lines when it alone is wider than the text. Before, the trailing widget could
  take the whole width less the 12 gap, so at text scale 3.1 on a 375-point phone a medium `SheenStatusPill` left a
  value such as "12" or a price 0 wide, in both directions. A value and a widget that fit side by side keep their
  line and their places.
- A new `holdDuration` on a `SheenPrimaryButton.hold` or a `SheenPressable` while the finger was down threw
  "setState() or markNeedsBuild() called when widget tree was locked" and left the button at 0.97 after the lift. The
  change now ends the press: the button springs back (with Reduce Motion its dimming ends), and nothing fires, at the
  old time or the new one. The next press waits for the new time.
- A press that turned disabled before the finger lifted stayed pressed: with `loading` turned on, a `SheenDisabled`
  put around the button or `onTap` set to null during a press, the lift left the button at 0.97 (dimmed with Reduce
  Motion), even after loading ended. The lift now springs it back whatever the button's state. A disabled press
  still starts no feedback.
- On iOS, macOS and the web a `SheenPrimaryButton.hold` gave VoiceOver the bare `SheenStrings.holdHint` as its hint,
  words written to follow "Double-tap and hold to", so it read "Hold to delete, button, confirm" and never said how
  to act. It now reads `SheenStrings.holdInstruction`. The docs of `SheenPrimaryButton.hold` said a screen reader
  gets a long-press action; they now say only TalkBack does.
- `SheenAvatar.initialsOf` takes each word's first letter or digit whole, with any marks on it. A word of emoji or
  punctuation gives no letter and is skipped ("Maria 🌸 Santos" gives "MS", where it gave "M🌸"), and a name with no
  letter shows the person glyph on the track colour, as no name does. Two Arabic initials sit apart, kept from joining
  into a word by a zero-width non-joiner; a Latin name keeps its plain two letters.
- The 0.6.21 entry lists `SheenChip.iconOnly`'s 44-point box under Changed, where it sat under Fixed, and says how it
  moves the chip's neighbours.

## 0.6.21

Every new option below defaults to the look a widget had before. Changed lists five widgets that draw the shapes of
their content inside a `SheenSkeletonScope`, where they drew their content or one slab (a loading page doesn't know
its steps, code, words or title yet), and the icon-only chip's tap box. Fixed lists a trailing pill that ran past a
narrow row at the largest text, a status pill whose wrapped label filled it edge to edge, and docs that named page
classes.

- `SheenPrimaryButton.hold`: a primary button that calls `onHeld` only after the finger stays down on it for
  `holdDuration`, for an action a stray tap must not start, such as an alarm. `holdDuration` is required and has no
  default: the app passes its own time, longer than zero. `onHeld` fires once per hold. A release before the time, a
  drag past the touch slop or a scroll that takes the pointer fires nothing, and a tap does nothing. While the finger
  is down the button darkens under `SheenColors.pressedOverlay` and scales to 0.97 (with Reduce Motion it dims
  instead), and it springs back when the hold fires. It draws no ring and no countdown. Every look of the default
  constructor applies: both variants, both sizes, both label lines, `icon`, `subLabel` and `SheenTone.danger`'s deal
  red. `onHeld` null dims the button to `SheenOpacity.disabled`, and `loading` ignores the hold. A screen reader gets
  a long-press action that calls `onHeld` at once, with no tap action. The default constructor stays as it was, with
  `onHeld` and `holdDuration` null.
- `SheenPressable.holdDuration`: how long the finger must stay down before `onLongPress` is called. A screen reader
  then gets the long-press action, and a tap action only with `onTap`. Null, the default, keeps Flutter's 500 ms
  long press. `SheenPressable.longPressHint` names what the long press does: TalkBack reads it with its long-press
  action ("Double-tap and hold to confirm"), and VoiceOver and the web, which have no long-press action, read it as
  the hint after the label. Null, the default, keeps the platform's words.
- `SheenStrings.holdHint` ("confirm"): what holding a `SheenPrimaryButton.hold` does, in words that follow
  "Double-tap and hold to". Apps pass their own texts, Arabic included.
- `SheenChip.capsuleOutset`: how far a `SheenChip.iconOnly` chip's box reaches past the capsule it draws (3 at the
  sides and 4 above and below when padded, 5 for a small chip; none when shrink-wrapped; null for a labelled chip).
  `SheenBadge` moves in by it.
- The docs of `SheenActionBanner`'s capsule action and flat glyph point to `SheenBannerAlign.top`, which keeps the
  glyph level with the title's first line and the capsule under the text. The centred glyph stays the default.

### Changed

- `SheenChip.iconOnly` lays out in a 44-point box (`SheenSpace.hit`) by default, as a labelled chip in the same row
  does, and the whole box takes taps: 3 past each side of the capsule and 4 above and below it (5 for a small chip).
  0.6.20 laid it out and took taps at the 38 x 36 it draws (38 x 34 small), under the 44 points the other chips take.
  The drawn capsule stays 38 x 36, a chip row beside labelled chips keeps its height, and a `SheenBadge` around the
  chip stays at the capsule's corner. Outside a `SheenChipRow`, beside other widgets in a `Row` or a toolbar, the
  larger box moves the chip's neighbours 6 points and can make the row 8 taller.
  `tapTargetSize: SheenTapTargetSize.shrinkWrap` keeps the drawn size as the box.
- `SheenStepsLine` inside a `SheenSkeletonScope` draws the shape of its steps. In `SheenStepsLook.bars` each 3-high
  bar is a square-ended block in the track colour, done and current bars too, and each label a block as wide as its
  bar at the label's line height (11.5 points at a 1.5 line height, 12 under the bar), an empty label too. In
  `SheenStepsLook.dots` each 20-point dot is a circle block with its check or number hidden, each joining line a
  2-high block with 1-point ends, and each label a block of its own size. The line says nothing to a screen reader.
  It drew its lit bars, checks and words before, and a page that wrapped it in one `SheenSkeletonBlock` got a slab.
  `SheenSkeletonKeep` keeps the line as it is.
- `SheenCodeField` inside a `SheenSkeletonScope` draws each box as a block in the track colour at the box's size and
  place, with its 16-point corners and the 12 between boxes, its digit hidden. The field takes no focus, no taps and
  no keyboard, says nothing, and its `autofocus` waits until the scope is gone. It drew its boxes, digits and focus
  ring before and took the focus, and a block wrapped around it hid the boxes in one slab.
- `SheenEmptyState` inside a `SheenSkeletonScope`, in either form: the circle (72, or 52 compact) or a bare glyph's
  28-point room is a round block, and the title, the message and the action are blocks of their own size with 7-point
  corners, the message one block over all its lines, as `SheenStatusHeader` draws its skeleton. It drew its circle
  and words before. `SheenStatusHeader` and `SheenStatusScreen` stay as they are.
- `SheenTextField` and `SheenPasswordField` with `SheenFieldLook.inset`, inside a `SheenSkeletonScope`, keep the box,
  its fill and its 1-point ring. The label, the value and a `hint` are blocks as wide as the box's text column at
  their lines' height (the 12.5-point label and the 17-point value at their 1.5 line height), a `leading` piece is a
  block of its size, and a `trailing` button stays hidden in its room. The field takes no focus, no taps and says
  nothing. The whole box was one block before. `SheenFieldLook.above` keeps its skeleton.
- `SheenPage` inside a `SheenSkeletonScope`: an empty `barTitle` or `barDetail`, for a page that doesn't know them
  yet, is a block in the bar's capsule, centred, as tall as the line it stands for (the 15-point semibold title and the
  12-point detail at a 1.2 line height, or the 17-point title alone) and 9 widths of its figure zero wide for the
  title, 6 for the detail. A line with words stays, and so does the rest of the bar. `SheenToolbarTitle` draws an
  empty line so anywhere inside a scope. The capsule stayed empty before.

No golden scene draws a `SheenSkeletonScope`, so none of the skeleton changes moves a golden.

### Fixed

- A `SheenListRow` with `SheenRowTrailingAlign.firstLine` in a narrow list overflowed its row when its trailing
  widget was wider than the text column under the title, such as a medium `SheenStatusPill` at the largest text size
  on a 375-point phone (a 265-point column). The trailing widget now takes at most the column's width, and a value
  before it ellipsizes in the room left. A `SheenStatusPill` given less width than its label wraps the label over more
  lines and grows taller, as the web pill's label wraps in a narrow column. Rows that fit keep their look.
- A medium `SheenStatusPill` sets its label on the web pill's line height of 1.5 (it was 1), centred in its 26
  points, and grows with the text: 26 times the text scale for one line, and a wrapped label keeps that line's space
  above and below it. Before, a wrapped or large label filled the pill edge to edge, and Arabic letters ran past its
  foot. At the standard size the pill stays 26 high and its label moves less than a point; the small pill stays as it
  was.
- The docs of `SheenEmptyState`, `SheenStateGlyph.bare` and a toast's link action describe the look in sizes and
  colours. They named the classes of one app's pages as sheen's web classes, and sheen's web components have none of
  them. Nothing draws differently.

## 0.6.20

Every new option below defaults to the look a widget had before. Changed lists one change to an existing widget, the
full empty state, and Fixed the action bar finding of 0.6.19's review and a grey figure on the bar, a page end hidden
under a tall bar, a large title that split its words, two screen-reader gaps (a status pill in list rows, a filter
tag), a glass tint under Reduce Transparency and the skeleton docs.

- `SheenPage.onRefresh`: pull to refresh. Pull the page down past its top and a `SheenSpinner` in the secondary
  text colour shows under the bar, centred in the gap the pull opens, its arc growing with the pull up to the quarter
  that turns. Pulled 100 points (the trigger distance of Flutter's Cupertino refresh control), the page calls
  `onRefresh` once and holds a room of 60 (`SheenSpace.hit` with `SheenSpace.s` above and below) open under the bar,
  where the spinner turns until the future completes. Then the spinner fades and the room springs closed. With Reduce
  Motion the spinner still turns, fades over `SheenMotion.reducedFade`, and the room closes in one step. The page pulls
  on every platform, a short page and a `centered` block included. A screen reader gets a "Refresh" action and hears
  "Refreshing" as a live region. Inside a `SheenSkeletonScope` the page offers no pull, and an error from the future
  goes to `FlutterError.onError`. Null, the default, leaves the page's list and its physics as they were.
- `SheenSpinner.value`: a value from 0 to 1 draws that share of the ring, clockwise from the top, and holds still: a
  progress ring. `SheenSpinner.arc` (.25) is the share the turning arc covers. Null, the default, keeps the turning
  quarter.
- `SheenStrings.refresh` ("Refresh") and `SheenStrings.refreshing` ("Refreshing"): the screen-reader words of a page
  that refreshes. Apps pass their own texts, Arabic included.
- `SheenEmptyState.glyph`: `SheenStateGlyph.bare` draws the glyph alone at 28 points, with no circle, as sheen's web
  filter messages do (`.k-fmsg`): in the tertiary text colour, or the tone's colour with a `tone` (red for
  `SheenTone.danger`), and 8 above the title in either form. `SheenStateGlyph.disc`, the circle, stays the default.
- `SheenChip.look`: `SheenChipLook.tonal` draws an unselected chip flat on the tonal fill of sheen's web chips
  (`SheenColors.fillTonalOnMuted`, the text colour at 5 % in light and white at 8 % in dark, `--sheen-tonal`), with
  no glass and no shadow and the label in the text colour. The fill is see-through, so the chip shows the same on a
  page, a card or a sheet. A selected chip stays inverted (a text-coloured fill under a label in the background
  colour), as the web chip draws it. Both sizes, `SheenChip.iconOnly` and every `SheenChipRow` layout take it, and
  the sizes stay as they are. `SheenChipLook.glass` stays the default.
- `SheenChoiceGroup.color`: the group hands it to its `SheenListGroup`, which fills its card with it, such as
  `SheenColors.sheet` for a sort list on a sheet's own ground with hairlines between its rows (`.o-fsort`). The rows
  and the accent check keep their look. Null, the default, keeps the surface on a page and the muted surface in a
  sheet.
- `SheenToast.show(action:)` takes the `SheenBannerAction` of `SheenActionBanner`. `SheenBannerAction.link` draws
  the action as a `SheenTextLink` with no fill, as sheen's web toasts draw Undo (`.k-flink`): the label at 13 points,
  semibold, in the accent text colour, 8 at each side, in a tap area of at least 44 points. It stays in the row or
  moves under the message as the capsule does, measured at its own width. `SheenBannerAction.button`, the 40-high
  tonal capsule, stays the default.
- `SheenPrimaryButton.tone`: `SheenTone.danger` fills the button with the deal red of sheen's web pages
  (`SheenColors.badge`, `--sheen-deal-fill`: #C62828 in light, #D93036 in dark) under a white label, as
  `.o-danger-btn` draws an action that can't be undone. Either variant keeps its recipe on the red (the theme's
  prominent glass or the satin capsule), its shadow recoloured at the recipe's own strength; the glyph, the second
  line, the spinner, the pressed shade and the disabled dim stay as they are, and Reduce Transparency or high
  contrast draws a solid red capsule. Null and `SheenTone.info` keep the accent; null stays the default. The other
  tones assert: no web page fills a button with them, and the dark theme lightens them for text, too light under a
  white label.
- `showSheenConfirmSheet(primaryTone:)` and `SheenConfirmSheetBody.primaryTone` hand the tone to the sheet's primary
  button, such as `SheenTone.danger` for "Cancel visit". Null, the default, keeps the accent.
- `SheenKeyValueLook.price`: the price breakdown of sheen's web pages (`.o-kv-price`), the tight card (24-point
  corners, 14 at the sides and 12 above and below, values semibold, 1-point lines) with denser rows, 7 above and
  below their text at 14.5 points. A row without `onTap` lays out at that height; a row with one keeps a tap area 44
  high.
- `SheenKeyValue.kind`: `SheenKeyValueKind.total` sets the label and the value at 17 points, bold, in the text colour
  (`.o-kv-total`); `SheenKeyValueKind.sub` sets a line under the row above it at 13 points in the secondary colour,
  its label 14 in from the start, the right in Arabic (`.o-kv-sub`). Both work in every look and in a
  `SheenSkeletonScope`. `SheenKeyValueKind.regular` stays the default.
- `SheenKeyValue.tone`: the value takes the tone's colour, such as `SheenTone.success` for a discount (`.o-green`),
  over the colour of its kind and of a link; the label keeps its own. Null, the default, keeps the value as it was.
- `SheenPhotoGrid`, `SheenPhotoThumbnail` and `SheenPhotoAddThumbnail`: photos in three equal square columns, 8
  apart across and down, from the start of the line (`.o-photos`). A thumbnail covers its cell with its image,
  clipped to 14-point corners, with an optional caption chip 6 in from its start and its foot: 10.5-point bold white
  text on black at 45 % (`SheenOnPhoto.shadow`'s black), 2 above and below and 6 at the sides, a long caption ending
  in an ellipsis (`.o-cap`). While the image loads or when it fails the thumbnail shows the gradient of a
  `SheenImagePlaceholder`, and in the dark theme the photo dims as a `SheenPhotoCard`'s does (78 % brightness, 90 %
  saturation) while the caption keeps its white. A screen reader hears the thumbnail as an image named by its
  `semanticLabel` or its caption, and as a button with `onTap`. The add thumbnail draws a 25-point camera in the
  accent text colour on the tonal fill (`.o-add`), reads as a button and dims with `onTap` null. Inside a
  `SheenSkeletonScope` every cell is a block of its size and corners. `SheenPhotoCard` and the thumbnails now draw
  their photos with one shared part, and the card looks as it did.

### Changed

- `SheenEmptyState`'s full form is the state block of sheen's web pages (`.o-state`), which every phone mockup page
  draws its empty, error and no-access states with: a 25-point glyph (the web's `.lg`) where it was 32, the title in
  `SheenType.title` (22, 1.2, bold) where it was 24, 10 between the title and the message where it was 6, and the
  message in `SheenType.subhead` at its 1.3 line height (was 1.45), at most 34 widths of its figure zero across (CSS's
  `34ch`, measured as `SheenStatusHeader` measures its `30ch`). The 72-point circle, its 16 to the title and the action
  18 under the text, at most 280 wide, stay, and so does the glass circle with no `tone` (the web block's tonal circle
  is `tone: SheenTone.info`). The compact form keeps its look. It moves the goldens that show a full empty state:
  `content_light`, `content_dark` and `content_rtl`.

### Fixed

- `SheenActionBar` with `SheenLabelLines.two` beside a figure (or `leading`) now wraps as sheen's web bar does
  (`flex-wrap` with an 8-point row gap and the text's 7em basis). While the button, its label on one line, leaves
  the figure 119 points, the bar keeps one line, laid out as with `SheenLabelLines.one`. Otherwise the button moves to
  a line of its own, 8 under the figure and at the bar's end, at its own width with its label on one line; a label
  wider than that whole line wraps to two in it. 0.6.19 kept the button beside the figure and wrapped its label in
  the room left after the figure's 119.
- `SheenActionBar` draws its figure, caption and button over its glass, above the glass's specular highlight and edge
  lines, which `SheenGlass` paints over its own child. A two-line bar whose button moved under the figure set the
  figure under the highlight, so in the light theme it drew grey (#3E4044 where the text colour is #101318), and a
  one-line bar's figure was a little lighter too. The glass, its blur, fill, highlight and shadow draw as before, and
  the content is clipped to the bar's shape as before. It moves the goldens that show an action bar: `surfaces_light`,
  `surfaces_dark` and `surfaces_rtl`.
- `SheenPage` measures its `bottom` widget and sets its end space and bottom fade by that height: the last content
  ends 24 above the bar's top at the end of the scroll, and the fade starts 12 above it. A bar taller than 72, such as
  a `SheenActionBar` whose label takes two lines, hid the page's last rows behind it even at the end of the scroll,
  since the page kept the room of a 72-high bar. Bars up to 72 keep the end space of 112 and the fade of 100. The
  `SheenBottomBarSpace` the page gives its fields follows the same height; `SheenBottomBarSpace.bar` stays 100. A bar
  that changes height later, such as one whose label wraps, moves the numbers a frame after it.
- `SheenPage.title` broke a word wider than its line at any letter, as Flutter breaks such a word: at text scale 3.1
  on a 375-point phone, "Notifications" and the one Arabic word "الحجوزات" each split across two lines. The large
  title breaks lines between words. A title with a word wider than the line takes the largest size at which that word
  fits, down to `SheenType.title`'s size (22 points) at the default text size; a word too wide even there ends the
  title's single line in "…". sheen's web title (`.t-large`) sets no ellipsis, clamp or word break for such a word,
  so the title shrinks first and cuts at that floor. A screen reader hears the whole title as a header. A title whose
  words all fit keeps its size and look at every text scale.
- A tappable `SheenListRow` with a `SheenStatusPill` as `trailing` says the pill's label. The row keeps its trailing
  widget out of its node and built its words from the title, subtitle, value and struck value alone, so "On the way"
  at the end of a row's first line was never heard, nor a pill centred at the row's end. The pill's label now follows
  the value, joined by ", ", wherever the pill sits, right to left too. A `semanticLabel` of the row's own still wins,
  other trailing widgets add nothing, and a static row's pill speaks for itself as before.
- `SheenFilterTag` had no semantics node of its own, so its label joined the nearest node above it: in a
  `SheenTextField`'s trailing slot the field's ("Search\nToday"), under a search field the node of the block around
  both. A screen reader never stopped on the tag. The tag is now a node that holds its label, with the remove button
  as the one node inside it, so a screen reader hears the label, then the button as `removeLabel`, in either
  direction. Without `onRemove` the button stays disabled and offers no tap. A `MergeSemantics` above the tag still
  takes in both, as it takes in every node under it. The tag draws and lays out as before.
- A `SheenGlass` of the prominent variant with a `style` of its own keeps that style's tint under Reduce Transparency
  or high contrast, where it drew the theme's accent. Only the red primary button passes one with another tint, so no
  other glass changes.
- The docs of `SheenSkeletonScope` and `SheenActionBanner` said a `SheenSectionNote` and a banner's message become a
  block as wide as their text. The block has always taken the column's width, as tall as all the lines; the words now
  say so. Nothing else changes.

## 0.6.19

Every new option below defaults to the look a widget had before. Changed lists the two changes to existing widgets, and
Fixed the grid finding of 0.6.18's review, a right-to-left bug in text direction and three more in list rows, skeletons
and section labels.

- `SheenChip.tapTargetSize`: `SheenTapTargetSize.padded` gives a chip a tap area at least 44 points square around
  what it draws. A padded `SheenChip.iconOnly` chip takes taps 3 past each side of its 38-point capsule and 4 above
  and below it (5 for a small chip), and a `SheenBadge` around it sits at the corner of that box. A labelled chip
  keeps `padded` and an icon-only chip `SheenTapTargetSize.shrinkWrap` by default, so neither moves. In a
  `SheenChipLayout.grid` cell the cell sets the box and the option has no effect.
- `SheenActionBar.labelLines`: `SheenLabelLines.two` hands its value to the bar's `SheenPrimaryButton`, so a long
  label wraps to a second line at a 1.2 line height with 10 above and below. The bar grows past its 72 and keeps 10
  above and below the button. Beside a figure the button leaves the figure at least 119 points (7em of the web bar's
  17-point text) and wraps its label in what is left. `SheenLabelLines.one` stays the default and keeps the bar as it
  was.
- `SheenSecondaryButton.loading`: as `SheenPrimaryButton.loading`, the button shows the primary's spinner (18 points,
  2.5 stroke) in the text colour, `SheenSpace.s` (8) before the label and in place of the icon, and ignores taps. It
  keeps its look and dims only when `onPressed` is null. A screen reader still hears the label once. `false` stays the
  default.
- `SheenSegmentedControl.overflow`: `SheenSegmentOverflow.scroll` keeps the equal segments while every label fits its
  share with 18 at each side, as sheen's web tabs pad theirs. Otherwise each segment takes its label's width and 18
  at each side (a glass label measured bold): when the segments fit the track together they share what it leaves
  equally, and when they don't they scroll sideways inside the track's rounded ends, with no scrollbar. The chosen
  segment scrolls into view, at once the first time and then on the lens's spring, and the lens or pill moves with
  it. Both looks, right to left; the control keeps its text at the system size. `SheenSegmentOverflow.ellipsis`
  stays the default.
- `SheenKeyValueCard.footer`: a widget that ends the card under its rows, inside its side insets, such as a
  full-width "See all" button. A standard card sets it 12 under the last row with 16 under it, the gap and inset of
  sheen's web card; a tight card sets it 8 under the last row with its 12 under it. A footer narrower than the line
  keeps to its start. Null, the default, leaves the card as it was.
- `SheenAvatarSize.xs` (18) and `SheenAvatarSize.xsOverlap` (7): the smallest faces, such as one or two people
  before a list row's second line in `SheenListRow.subtitleLeading`, which sets them 4 before the subtitle and
  centred on its line. An xs face sets its initials at 9 points, and a stack of xs faces draws a 1.5-point ring and
  an 8-point count. Every other size keeps its 2-point ring, its initials at 0.38 and its count at 0.35 of its size.
- `SheenTileRow.trailingWrap`: `SheenTrailingWrap.wrap` keeps the trailing widget at the end of the row while the text
  keeps 5.5 times the row's text size beside it (93.5 points at the default 17, more at larger text sizes). Narrower,
  the widget moves to a line of its own under the row, at the end and 6 below, and the text takes the room up to the
  row's end; the leading widget and the text stay centred on the first line. Right to left, the end is the left.
  `SheenTrailingWrap.inline`, the default, keeps the widget on the row as before.
- `SheenDisabled(child:)`: an action that can't be used for now, such as a row while the app is offline. It dims its
  child to `SheenOpacity.disabled` (40 %) and takes its taps, hover and focus away. A screen reader hears it as
  disabled: a `SheenPressable` inside it, which sheen's buttons and rows are built on, reads as a disabled button
  whatever its `onTap` says. In a `SheenListGroup` a wrapped row dims the hairline above it with it, as the row's own
  top border on sheen's web pages; the hairline under it and the group's ground stay at full strength.
- `SheenTabBar.onSearch` takes null: the circle keeps its place, dims to `SheenOpacity.disabled` (40 %), takes no taps
  and reads as a disabled button, as a `SheenChip` with no `onTap` does. A circle on its own glass (prominent, or the
  minimized bar's) dims with its glass; on regular glass the full bar's circle is the bar's own glass, so its glyph
  dims. A slide along the bar stops the lens at the last tab. The parameter stays required, and a callback changes
  nothing.

### Changed

- A chip in a `SheenChipLayout.grid` cell keeps no room at its capsule's sides and sets its label in tabular figures,
  so a long label takes the whole capsule and times line up down the columns. Sheen's web start-time grid
  (`.o-times`) sets its chips so, and 0.6.18's grid kept the side room and proportional figures of a scroll row.
  Scroll and wrap rows keep both.
- `SheenSectionLabel` spaces its letters .06em apart in left-to-right text, 0.78 at its 13 points, where it set 0.5.
  sheen's web section heads (`.o-section`) set `.06em`, and every mockup page draws its section labels with them. It
  moves the left-to-right goldens that show a section label (`patterns_light`, `patterns_dark`).

### Fixed

- A `SheenChipLayout.grid` of small chips sets its rows 8 apart, as 0.6.18 said, where they sat 10 apart. In a grid
  cell a chip's box now reaches 4 above and 4 below its capsule at either size.
- `sheenTextDirectionOf` skips the text inside bidi isolates, as rule P2 of Unicode's bidi algorithm (UAX #9) does:
  from LRI, RLI or FSI (U+2066 to U+2068) to its matching PDI (U+2069), nested isolates counted, or to the end of the
  text when none matches. A right-to-left mark (U+200F) reads right to left and a left-to-right mark (U+200E) left to
  right. Before, it took the first letter even inside an isolate, so an Arabic line that isolates each Latin name, such
  as a `SheenKeyValueCard` value of two names joined by "و", read left to right with its first name at the left. A text
  whose letters all sit inside isolates gets null, as a text with no letter does.
- `SheenListRow` and `SheenTileRow` set their own texts (title, subtitle, value, caption) at the start, the right in
  right-to-left text. Inside a `DefaultTextStyle` that centres its text, such as a `SheenStatusScreen`'s details, a
  list row's title alone centred across the row, and a title or subtitle that wrapped centred its lines, while a short
  title over a subtitle kept to the start. Outside such a style nothing moves.
- `SheenActionBanner` and `SheenSectionNote` drew their text and glyph inside a `SheenSkeletonScope`. Inside a scope
  a section note and a banner's message are one block as wide as their text and as tall as all their lines, and a
  banner's title and capsule action are blocks of their own size, all with 7-point corners. The 36-point glyph circle
  keeps its shape in the track colour, and a flat glyph is hidden in its room. The banner keeps its card or note,
  leaves its text link drawn, takes no taps and says nothing to a screen reader. Outside a scope both stay as they
  were.
- `SheenSectionLabel` spaced its letters 0.5 apart in right-to-left text too, which pulled joined Arabic letters
  apart. Right to left it sets no letter spacing, as sheen's web pages do for Arabic.

## 0.6.18

Every new option below defaults to the look a widget had before. Changed lists the six changes to existing widgets, and
Fixed the four findings of 0.6.17's review and one right-to-left bug in text fields and sheets.

- `SheenActionBanner.title` is optional. With a `message` alone the banner draws that one line beside its glyph in
  `SheenType.footnote` (13 points, 12.5 on a `SheenBannerFill.tinted` note). With `fill: SheenBannerFill.muted` and a
  flat glyph it is the alert note of sheen's web pages: `SheenColors.surfaceMuted`, 18-point corners, 14 above and
  below, 16 at the sides, the 18-point glyph 12 before the line. The banner asserts a title or a message.
- `SheenStatusHeader`: the glyph, title and message of a `SheenStatusScreen` as a block among a `SheenPage`'s
  children, on a page that keeps its bar and back button. It takes `hero` and `tone` as the screen does, with
  `SheenStatusHero.tile` by default: a 96-point tile with 30-point corners and a 44-point glyph. Tile, title and
  message sit 12 apart. The title is `SheenType.title` (22/700) and a screen reader hears it as a header. The message
  is `SheenType.subhead`, 15 at a 1.3 line height, at most 30 widths of its figure zero across (CSS's `30ch`).
  `SheenStatusScreen` draws its glyph, title and message with it.
- `showSheenSheet`, `showSheenCustomSheet` and `SheenSheetRoute` take `fit`. `SheenSheetFit.content` opens the sheet
  at its content's height, at most the large fraction of the screen; taller content scrolls in a
  `SingleChildScrollView` with the sheet's scroll controller. A drag past half its height or a fling down closes it,
  and a shorter drag springs back. `SheenSheetFit.detents`, the default, keeps the medium and large detents.
- `SheenSheetBody.title` and `showSheenSheet`'s `title` are optional. Without a title the sheet has no header: the
  grabber 12 from the top in `SheenColors.track`, the content 16 under it and 16 from each side, and the screen's
  bottom inset (24 at least) under that. A screen reader closes the sheet from the grabber. A subtitle, Done or
  `trailing` needs a title, and the body asserts it.
- `SheenSheetBody.titleSize` and `showSheenSheet`'s `titleSize`: `SheenSheetTitleSize.large` sets the title in
  `SheenType.title` (22/700) at the header's start whatever `titleAlign` says, with its subtitle in `SheenType.subhead`
  under it. `SheenSheetTitleSize.regular`, the default, keeps the 17-point headline.
- `SheenSheetClose.end`: a 34-point close circle in `SheenColors.track` at the header's end, 16 from the sheet's edge,
  with a 44-point tap area and the cancel label for a screen reader. It takes Done's place, and the body asserts no
  `doneLabel` and no `trailing`. `SheenSheetClose.button` stays the default.
- `SheenPhotoCard`: a photo with a caption at its foot, such as a room at the top of a detail page. The image covers
  the card at `height` (120 by default) with `SheenRadius.photo` (20) corners. A 17-point semibold title and an
  optional 13-point `subtitle` in `SheenOnPhoto.text` sit 16 in from the foot's start corner, over a scrim that starts
  28 above the text. While the image loads, or when it fails, the card shows a `SheenImagePlaceholder`'s gradient. In
  the dark theme the photo dims to 78 % brightness and 90 % saturation. At large text sizes the card grows past
  `height`. A screen reader hears title and subtitle as one label; `onTap` makes the card a button.
- `SheenOnPhoto.scrim`: the darkened foot of a photo with text on it, clear at the top and black at 72 % at the
  bottom. `SheenPhotoCard` draws it, and `SheenCityTile` takes its gradient from it with no change to its look.
- `SheenColors.pressedOverlay`: black at 18 % over a filled control you hold, the same in both themes. A held
  `SheenPrimaryButton` draws its darker fill with it, with no change to its look.
- `SheenChip.size`: `SheenChipSize.small` draws a 34-point capsule with 13 at the sides and a 13.5-point semibold
  label. `SheenChipSize.regular`, the default, keeps the 36-point chip. `SheenControlSize.chip` (36) and
  `SheenControlSize.chipSmall` (34) name the two heights.
- `SheenChip.iconOnly`: a chip with a 16-point glyph alone and 11 at each side, 38 wide, such as a Filters button at
  the start of a row of chips. It takes `size`, inverts when selected and lays out at the size it draws, so a
  `SheenBadge` around it sits at its corner. A screen reader hears its `semanticLabel`.
- `SheenBadge.tone`: `SheenTone.info` paints the accent with `onAccent` figures, such as a count of the filters that
  are on. Its count sits 4 past the child's top and end and has no ring. The other tones paint their tone colour with
  figures that read on it, and their count keeps the 1.5 ring of the surface colour, 6 past the top and 8 past the
  end. A dot keeps its place and ring in every tone. `SheenTone.danger` stays the default.
- `SheenBadge.dot` takes `placement`: `SheenBadgePlacement.inset` sets a 9-point dot inside a 44-point round button,
  such as a bell, 9 from its top and 10 from its end, with a 2-point ring of the surface colour. Right to left, the
  end is the left. `SheenBadgePlacement.corner`, the default, keeps the 10-point dot 2 past the top-end corner.
- `labelLines` on `SheenPrimaryButton`, `SheenSecondaryButton` and `SheenButtonRow`: `SheenLabelLines.two` lets a
  long label wrap to a second line, centred at a 1.2 line height with 10 above and below. The button grows from its
  usual height and keeps the one-line capsule's corners, and a label past two lines ends in an ellipsis. A row gives
  its value to the buttons that leave theirs null. `SheenLabelLines.one` stays the default. `SheenButtonRow` is a
  `StatelessWidget` over the same layout.
- `SheenDayCalendar`: one month to pick one day from, with no month arrows. Seven columns 4 apart under 11-point
  semibold weekday heads; each day is 36 high with 18-point corners and 13-point tabular figures. The `picked` day
  fills with the text colour and sets its figure bold in the background colour. `isDayOff` sets a day in the tertiary
  text colour and takes its tap away; `isMarked` draws a 2-point accent line along the day's foot. It takes
  `weekdayLabels`, `firstDayOfWeek` and `dayLabel` as `SheenDateRangeCalendar` does, mirrors right to left, and reads
  each day to a screen reader as a button with its date. `SheenDateRangeCalendar` shares its month grid and keeps its
  look.
- `SheenChipLayout.grid`: a `SheenChipRow` of equal cells, `columns` across (4 by default), such as a set of start
  times. Each capsule fills its cell and centres its label, 8 from the next one across and down. At the largest text
  sizes the grid takes one column fewer, and one at least.
- `SheenType.largeTextScale` (1.3) and `SheenType.isLargeText`: the text scale past which a layout takes its form for
  the largest text sizes. iOS xxxLarge sets text about 1.35 times its size and passes it.
- `SheenRowDensity.medium`: a `SheenListRow` at least 52 high, 16 at the sides and 12 above and below, with 12
  between its parts. A one-line row with a glyph tile is 54 high. `SheenRowDensity.compact` stays the default.
- `SheenListRow.leading` and `SheenTileRow.leading`: a widget in the glyph tile's place, such as a small `SheenAvatar`
  or a stack of faces. At 30 points high the row keeps its height and its text start; a wider widget moves the text
  by its width. Screen readers skip it. A tile row takes `icon` or `leading`, so `SheenTileRow.icon` is optional.
- `SheenListRow.trailingAlign`: `SheenRowTrailingAlign.firstLine` ends the title's line with the value or trailing
  widget, such as a `SheenStatusPill`, with the subtitle 2 under that line and a tappable row's chevron centred after
  them. In a `SheenListGroup` narrower than 18 times its text size, these rows move their value and trailing widget
  under the text, 5 below and at the start. The group measures its own width, so its rows switch as one list.
  `SheenRowTrailingAlign.center` stays the default.
- `SheenListRow.valueFigures`: `SheenFigures.tabular` sets the value in tabular figures, for counts, times and amounts
  that line up from row to row, and `SheenFigures.apply` adds the choice to any style. `SheenFigures.proportional`
  stays the default.
- `SheenChoiceGroup<T>`: the choices as one `SheenListGroup` in a page's own flow, as tall as its rows, with no scroll
  and no filter field. Each choice is a `SheenListRow` of `SheenRowDensity.medium`, 54 high with a glyph tile and 52
  without, its title in bold over its detail. The current one carries an 18-point check in the accent text colour at
  its end, and the other rows keep the check's room. A screen reader hears a radio group. `SheenChoice.icon` puts a
  glyph on a 30-point tile before the title.
- `SheenStatRow` of `SheenStat(value:, label:)`: figures side by side on tiles of equal width, such as the totals at
  the top of a summary. Each tile takes the surface colour (the muted surface in a sheet), 18-point corners and 12
  inside, with a 20-point bold tabular value 2 over a caption-size label in the secondary text colour. Tiles sit 8
  apart, and a line takes its tallest tile's height. At the largest text sizes they wrap, as many to a line as fit at
  140 points or wider. A screen reader hears each tile as its value and label, such as "12 Done".
- `SheenGround` tells the widgets under it the colour of the surface they sit on. `SheenCard` places one with its
  fill, and so does `SheenListGroup`.
- Icons `list` (three lines with a dot before each) and `box` (a box seen from a corner): stroke glyphs drawn like the
  rest of the set. Neither mirrors right to left.
- `SheenCheckBox(value:, onChanged:, semanticLabel:)`: the box of a `SheenCheck` with no label beside it, such as at
  the end of a list row. It draws the same 24-point box in the middle of a 44-point tap area;
  `tapTargetSize: SheenTapTargetSize.shrinkWrap` lays it out at 24 for a row that toggles it on its own tap. A screen
  reader hears a checkbox named `semanticLabel`; without `onChanged` it dims to 40 % and reads as disabled.
- `SheenTextField.minLines` and `maxLines`, as Flutter's `TextField` takes them: `minLines: 3, maxLines: null` is a
  note that starts three lines tall and grows as its text wraps. A field of several lines keeps 14 above and below its
  text, and its return key starts a new line unless `keyboardType` says otherwise. `maxLines: 1` stays the default.
- `SheenTextField.look` and `SheenPasswordField.look`: `SheenFieldLook.inset` puts the label inside the box, as
  sheen's web fields do. The box has 10 above and below, 16 at the sides, 16-point corners, the surface colour and a
  1-point ring in the separator colour; the 12.5-point semibold label sits 2 over the 17-point value. Focused, the ring
  turns 1.5 points in the accent text colour with a 4-point halo of the accent at 24 %; with an `error` it is 2 points
  in the danger colour. The ring lies over the padding, so the box keeps its size, and a tap on any part of the
  box focuses the field. `SheenFieldLook.above` stays the default.

### Changed

- `SheenStatusScreen` sets its message in `SheenType.subhead`, 15 at a 1.3 line height and at most 30 widths of its
  figure zero across, where it used body 17 at 1.45. Its primary button is `SheenControlSize.button` (48) high, where
  it was 54, and the secondary button spans the screen under it, where it took its label's width. The 12 between them
  stays, and with `SheenPrimaryPlacement.bar` the bar keeps its height. The four mockup pages that draw a status screen
  set it so. It moves the app screens F-071, F-072, F-073 and F-180.
- `SheenCodeField` sets its digits in 28-point bold tabular figures, where it used `SheenType.title` at 22, and rings a
  resting box with 1.5 points in the separator colour, where it drew 1. The mockup pages that draw a code field draw
  28/700 digits and a 1.5 ring. The next box's 2-point ring while the field has focus stays, and the room under the
  caret line follows the new digits. It moves every app screen with a code field.
- `SheenBadge` paints `SheenColors.badge`, the red of the tab bar's badge, with white figures, where it painted the
  constant `SheenTint.red`. Its ring takes the surface colour in place of the background. Sheen's web badges draw
  these colours, and a badge matches the tab bar's. `SheenBadge.color` carries `@Deprecated`: read the fill from the
  theme, or pass `tone`.
- A `SheenChip` with `onTap` null dims to `SheenOpacity.disabled` (40 %), as the primary and secondary buttons do, and
  a screen reader hears it as disabled. At full opacity it looked like a choice you could tap; sheen's web chips dim
  when they are unavailable.
- `SheenChipRow` with `SheenChipLayout.wrap` centres its children on each line, so an icon-only chip lines up with the
  labelled chips beside it. A row of chips of one height looks as before; a child of another height, such as a
  `SheenFilterTag`, sits in the middle of its line in place of its top.
- `SheenAvatarStack` rings its faces and its count with the fill of the `SheenCard` or `SheenListGroup` around it
  (`SheenGround`), else the page background as before. On a card the rings took the background, a shade off the
  card's fill; sheen's web face stacks ring with the surface they sit on.

### Fixed

- `SheenSkeletonScope` covers more parts. A `SheenSwitch` keeps its 51 × 31 capsule in the track colour with no knob,
  and a `SheenAvatar` its circle, each face and the count of a `SheenAvatarStack` in its ring. A `SheenChip` of either
  size or with a glyph alone, and the box of a `SheenTextField` or `SheenPasswordField` of either look, turn into
  blocks of their size with 7-point corners; a field's label over its box and its error turn into lines, and the field
  takes no focus. A `SheenKeyValueCard` draws each label and value as a block of its own size. Of the new parts, the
  scope covers `SheenCheckBox`'s box, `SheenPhotoCard`, `SheenStatusHeader` (its tile in the track colour, its title
  and message as blocks), `SheenStatRow`'s figures and `SheenDayCalendar`'s weekday heads, and a `SheenChoiceGroup`
  hides its check. Outside a scope they look and behave as before.
- A `SheenTimeline` step with no `semanticLabel` reads its state's word after its label, as in "Ordered, done", then
  its detail and its time, so a screen reader tells the four states apart. The words come from
  `SheenStrings.stepDone`, `stepCurrent`, `stepUpcoming` and `stepFailed` ("done", "current", "upcoming", "failed");
  translate them on `SheenScope.strings`. Before, the current step alone said anything ("selected", which it keeps).
- `test/repro/page_capture_test.dart` drops its skipped test of a scenario that throws in build: that case crashes
  flutter_tester, so CI can't run it. The file's doc keeps the cause.
- The `SheenTileRow` dartdoc example uses neutral copy.
- In an app without Material's localizations (a `WidgetsApp` or a `CupertinoApp`), a right-to-left page kept its
  direction outside sheen's text inputs and sheets only. sheen adds Material's English localizations around a text
  input's value and a sheet's content, and those set left to right under them: an Arabic value in a `SheenTextField`,
  `SheenPasswordField` or search field started at the left, and a sheet's title, close button and content kept their
  English sides. Both now take the direction of the page around them. A field with `textDirection` keeps it.

## 0.6.17

Every new option below defaults to the look a widget had before. The two changes to existing widgets are listed under
Changed.

- `SheenFilterTag.tapTargetSize` and `SheenTapTargetSize`, in the manner of Flutter's `MaterialTapTargetSize`.
  `SheenTapTargetSize.shrinkWrap`, the default, keeps the remove button's tap area inside the tag: the 22-point
  button, the 2 points before it and the 4 after it, at the tag's full 30-point height. `SheenTapTargetSize.padded`
  gives the button a `SheenSpace.hit` square over the tag's last 44 points, and the tag then lays out 44 high, as in
  0.6.16.
- `SheenSkeletonScope`: the sheen widgets under it draw a skeleton of themselves while their content loads. Build the
  page you will show, with placeholder content, inside it. Each line of text in a `SheenListRow`, a `SheenTileRow`, a
  `SheenSectionLabel` and a `SheenPage`'s large title and subtitle becomes a block in the track colour, as wide as its
  column and as tall as its line, with 7-point corners. A glyph tile keeps its shape in the track colour and hides its
  glyph. A `SheenStatusPill`, a `SheenPrimaryButton` and a `SheenSecondaryButton` become blocks of their own size. The
  blocks pulse to 55 % opacity and back every 1.4 seconds, and hold still with Reduce Motion. A `SheenPage`'s bar, back
  button, trailing control and bottom bar stay as they are. Rows take no taps, and a screen reader hears the scope's
  `label` in place of the placeholders. `SheenSkeletonKeep` keeps part of a page as it is, such as a row of tabs, and
  `SheenSkeletonBlock` turns your own content into a block.
- `SheenMotion.pulse` and `SheenMotion.easeInOut`: a pulse that repeats while something waits, 1.4 seconds to go
  down and come back, and CSS's `ease-in-out` curve (`cubic-bezier(0.42, 0, 0.58, 1)`) for each half of it.
  `SheenSkeletonScope` pulses with them, and `tool/motion.json` carries both for the web tokens.
- `SheenTimeline` and `SheenTimelineStep`: a vertical list of steps joined by a line, such as the history of an order.
  Each step has a label, an optional detail line under it, an optional time at the end and a `SheenStepState`. A done
  step's 12-point dot takes the success colour, the current one the accent with a 4-point halo of it at 25 %, an
  upcoming one the track colour and a failed one the danger colour. A 2-point line in the track colour joins the dots,
  and each dot but the current one keeps a 3-point ring of the surface colour where it meets the line. Labels are
  15-point semibold, the detail line and the time 13 points in the secondary text colour, and steps sit 16 apart. In
  right-to-left text the dots sit at the right.
- `SheenStepState`: done, current, upcoming or failed. `SheenStepsLine` counts its steps with it
  (`SheenStepState.of`); its parameters and its look stay as they were.
- `SheenStepsLine.look`: `SheenStepsLook.bars` draws one bar per step instead of numbered dots, all the same width, 3
  high and 6 apart, with the step's label 12 under it in 11.5-point semibold. Done steps and the current one draw the
  bar in the accent text colour and the label in the text colour; later steps draw the bar on the track and the label
  in the tertiary text colour. Each label keeps one line and ends in an ellipsis past its bar. `SheenStepsLook.dots`,
  the default, keeps the numbered dots.
- `SheenBarTitleFit.fillToEnd` on `SheenPage.barTitleFit`: as `fill`, but with no `trailing` control the capsule runs
  from the back button to the page's end inset, where `fill` keeps a button's room. With a trailing control it is
  `fill`.
- `SheenListRow.density`: `SheenRowDensity.comfortable` sets the row as sheen's web list rows do: at least 52 high, 16
  at the sides and 14 above and below, with 14 between the tile, the text, the value and the trailing widget or
  chevron. A one-line row with a glyph tile is 58 high. `SheenRowDensity.compact`, the default, keeps the 50-point row.
- `SheenSegmentedControl.look`: `SheenSegmentedLook.tonal` draws the flat tabs of sheen's web pages. The track is the
  tonal fill (`SheenColors.fillTonalOnMuted`), 48 high with 4 on every side. Segments are 40 high, 2 apart and of
  equal width, with 18 at each side of the label. The chosen segment sits on a surface pill with no ring and no shadow,
  and every label is 15-point semibold, in the text colour when chosen. With counts, a 13-point label sits over a
  14-point count. The pill slides on the lens's spring, and the look is the same on a page and in a sheet.
  `SheenSegmentedLook.glass`, the default, keeps the glass control.
- Icon `broom`: a stroke glyph of a broom, drawn like the rest of the set.

### Changed

- `SheenFilterTag` lays out at the 30 points it draws, so a row of applied tags keeps 30-point lines. 0.6.16 gave its
  remove button a 44 × 44 tap area by growing the tag's box to 44: each line of tags then sat 14 points lower, and a
  tap on the label's last 16 points removed the filter. The tap area is now 28 × 30 at the tag's end; pass
  `tapTargetSize: SheenTapTargetSize.padded` for 0.6.16's box.
- A screen reader can tap a toast that has no action, and the tap hides it, as a finger's tap does. A toast with an
  action keeps its message node and its action button.

## 0.6.16

Every new option below defaults to the look a widget had before. The changes to existing looks are listed under
Changed.

- `SheenChip.count`: a number after the label, such as how many results a filter option leads to. It sits 8 after
  the label in the caption size, medium weight and tabular figures, in the label's colour at 65 %. A screen reader
  hears it after the label.
- `SheenChipRow.layout`: `SheenChipLayout.wrap` lays the chips out on as many lines as they need, `spacing` apart
  across and down, without scrolling. `SheenChipLayout.scroll`, the default, keeps one line that scrolls sideways.
- `SheenFilterTag`: a filter that is on, such as "Maria ×" over a filtered list. It is 30 high, the accent at 10 %
  over the surface with a ring of it at 28 %, a 13.5-point semibold label in the accent text colour and a remove
  button at the end. Only the button acts, and a screen reader hears it as its own `removeLabel`. Its tap area is
  `SheenSpace.hit` square over the tag's last 44 points, so the tag takes a box 44 high and draws in the middle of it.
- `SheenSheetBody.footerButtons`: buttons at the foot of a sheet, such as Clear all and Show 9 results. They share
  the width equally, 10 apart, 12 under the content and clear of the home indicator (24 at least). A label that does
  not fit its share puts each button on a line of its own.
- `SheenButtonRow.widths` and `spacing`: `SheenButtonWidths.equal` gives each button the same width.
  `SheenButtonWidths.label`, the default, shares the row by the labels, `SheenSpace.s` apart.
- `showSheenSheet` and `SheenSheetBody` take `close` and `titleAlign`. `SheenSheetClose.none` leaves the close button
  out; the sheet still closes when dragged down or from the dim, and a screen reader closes it from the grabber.
  `SheenSheetTitleAlign.start` sets the title and its line at the start, 16 from the sheet's edge without a close
  button.
- `showSheenConfirmSheet` and `SheenConfirmSheetBody`: a sheet that asks before an action. The grabber of
  `SheenSheetBody`, a centred title and message, then a primary button over a secondary one, both 48 high and spanning
  the sheet. It returns true, false, or null when you dismiss it.
- `SheenListRow.subtitleLeading`: a small widget at the start of the subtitle's line, 4 before its text, such as the
  faces of the people a row names. The subtitle then keeps to one line.
- `SheenDateRangePicker.firstDay` and `SheenDateRangeCalendar.firstDay`: the first day you can pick, such as six
  months back for a range in the past. Today stays the first day when you leave it out.
- `SheenEmptyState.tone`: a flat circle instead of glass, with the glyph in the tone's colour. `SheenTone.info` draws
  the tonal fill with the glyph in the accent text colour; `SheenTone.danger` draws red at 14 %, `SheenTone.warning`
  at 16 %.
- `SheenButtonSize.small` on `SheenPrimaryButton.size` and `SheenSecondaryButton.size`: a 40-point capsule
  (`SheenControlSize.buttonSmall`) with 16 at the sides (`SheenButtonInset.small`) and a 14.5-point label, such as
  Retry under an error.
- `SheenPage.centered`: a block after the children, centred in the height they leave, such as an empty or error
  state under a row of tabs. A taller block follows the children and scrolls with them.
- `SheenStatusPill.size`: `SheenPillSize.medium` draws the pill 26 high with a 13-point bold label, 10 at the sides
  and the tone at 16 %. `SheenPillSize.small` keeps the 12-point pill.
- `SheenStatusScreen.placement`: `SheenStatusPlacement.top` sets the glyph 24 under the screen's 24-point top padding
  (48 under the top inset), or 24 under the 16-point gap that follows `aboveIcon` (40 under that content), with the
  spare height between the content and the actions. `SheenStatusScreen.detailsGap` sets the space between the message
  and the details, 18 by default.
- `SheenToast.show(..., width:)`: `SheenToastWidth.fill` spans the toast across the page, 16 from each side, as a card
  with 18-point corners, 12 above and below and 14 at the sides. `SheenToastWidth.content` keeps the capsule.
- `SheenKeyValueCard.look`: `SheenKeyValueLook.tight` sets the card with 24-point corners, 14 at the sides and 12 above
  and below, rows 11 above and below, 15-point text with semibold values and 1-point lines.
- `SheenTabShell`: the current tab's page under a floating tab bar. The bar floats 16 from the sides and 8 above the
  bottom inset, and the page's `MediaQuery` padding gains the bar's height and those 8, so a `SheenPage` keeps its
  last rows and its bottom bar clear of the tab bar.
- Icon `camera`: a stroke glyph of a camera, drawn like the rest of the set.
- `SheenCodeField` counts the boxes' height under the caret line in its scroll padding. With the keyboard up, the whole
  boxes now come clear of a page's bottom bar, where 0.6.15 left their lower part under it.

### Changed

- A tab's badge fills with the new `SheenColors.badge`: the danger colour where white figures read on it at 4.5:1,
  else a deeper red (#D93036). In the dark theme that replaces the danger text colour, which white figures read on at
  2.5:1. The light theme keeps its red.
- A tab badge's figures take the on-colour of the badge's fill (`SheenColors.onColorFor`) instead of `onAccent`, which
  gives white on both reds. With a light accent, whose `onAccent` is near-black, the figures turn from near-black to
  white. With an accent whose `onAccent` is white, they stay as they were.
- A disabled `SheenSwitch` and `SheenCheck` dim to `SheenOpacity.disabled` (.4) instead of .5, as the other controls
  do.
- `SheenToast` draws its glyph, message and action above the glass, so the glass highlight no longer greys the first
  line of a toast whose action sits under its message.
- `SheenBannerFill.tinted` sets its title and message at a 1.5 line height, as sheen's web pages set the note.
- A `SheenChip` says its label once: the chip's visible words no longer repeat after its label for a screen reader.

## 0.6.15

Every new option below defaults to the look a widget had before.

- `SheenListRow.below`: a widget under the title and subtitle, such as a `SheenStatusPill` for the state of what the
  row shows. It sits at the start, 5 points under the text, and the tile and chevron stay centred on the taller row.
  On a tappable row a screen reader hears its words after the row's label.
- `SheenTileRow`: the head of a card that names one thing, such as a booking. The glyph tile of a `SheenListRow`,
  then a `caption` (`SheenType.caption`), the `title` (`SheenType.headline`) and a `subtitle` (`SheenType.footnote`),
  with an optional `trailing` widget, such as a status pill, `SheenSpace.m` apart and centred on the row.
- `SheenListRow.glyphColor` and `SheenTileRow.glyphColor`: the glyph's colour on the tile, such as
  `SheenColors.onColorFor(tile)` on a light tile colour of your own. When null the glyph stays white
  (`SheenTint.glyph`) on any tile colour you give, and the accent tile takes `SheenColors.onAccent`, which the default
  themes keep white.
- `SheenButtonRow`: buttons side by side, `SheenSpace.s` apart. Each takes its label's width plus an equal share of
  what is left, so one button spans the row and two share it by their labels. A button that does not fit moves to a
  line of its own and spans it. Give it buttons with `expand: true`.
- `SheenControlSize.button` (48): the height of a secondary button and of a satin primary button beside it, so an app
  sets a primary button in a `SheenButtonRow` to the others' height without a number of its own.
- `SheenSectionLabel.actionLabel` and `onAction`: a text link at the end of the label's line, such as "See all 18",
  in the footnote size, regular weight and the accent text colour, on the label's baseline. Its tap area takes in
  the space above and below the label, so it reaches 44 points without moving the line.
- `SheenTextLink.weight` and `SheenTextLink.padding`: a regular-weight link beside small text, and space around the
  label inside the tap area.
- `SheenEmptyState.action`: a way out under the text, such as a primary button. It sits 18 points under the text, as
  wide as the room allows up to 280 points, and stretched to that width.
- Icon `sofa`: a stroke glyph of a sofa, drawn like the rest of the set.
- `SheenStatusScreen.hero`: `SheenStatusHero.tile` draws the glyph 44 points on a 96-point tile with 30-point corners,
  tinted with 12 % of the tone (of the accent for `SheenTone.info`), with 12 points between the tile, the title and the
  message. `SheenStatusHero.circle`, the default, keeps the 72-point circle.
- `SheenStatusScreen.primaryPlacement`: `SheenPrimaryPlacement.bar` puts the primary action in a `SheenActionBar`
  that floats at the bottom of the screen, as a `SheenPage` bottom bar, with the content scrolling under it and still
  centred. `SheenStatusScreen.primaryVariant` picks the button's look, such as `SheenPrimaryVariant.satin`.
  `SheenPrimaryPlacement.content`, the default, keeps the full-width button at the end of the content.
- `SheenStatusScreen.aboveIcon`: content at the top of the screen, such as a banner that says the app is offline. It
  spans the page's side insets, `SheenSpace.l` or more above the glyph.
- `SheenBannerFill.tinted`: a compact note in the banner's tone, such as an offline warning. The tone at 16 % over the
  surface, opaque and flat, with 16-point corners, 14 at the sides and 10 above and below, the glyph 10 from the text,
  and a 14-point title over a 12.5-point message.
- `SheenActionBanner.align`: `SheenBannerAlign.center` centres the glyph and the link on the text, such as on an alert
  with a flat glyph and no action. `SheenBannerAlign.top` sets them level with the title. Null keeps the look the glyph
  style and the action give.
- Accessibility: a disabled `SheenPressable` no longer offers screen readers a tap. It still takes a tap on the
  screen, so a tappable parent does not run. A disabled `SheenFloatingButton` or `SheenTextLink` dims to
  `SheenOpacity.disabled`, as the other buttons do.
- `SheenToast.show(..., placement:)`: `SheenToastPlacement.belowBar` shows the toast 6 under a `SheenPage`'s bar, so
  the bar's buttons stay in sight. `SheenToastPlacement.top`, the default, keeps it 8 under the safe area, over the bar.
- `SheenToast.show(..., edge:)`: `SheenToastEdge.ring` draws a 1.5-point ring of the toast's tone at 60 % inside its
  edge, such as round a failure. `SheenToastEdge.plain`, the default, keeps the glass edge alone.
- `SheenPage.barTop` (7) and `SheenPage.barBottom` (51): where the page's bar starts and ends under the safe area.
  The page reads them, and so does a toast placed under the bar.
- `SheenCodeField` keeps the bottom bar's height clear under its boxes when it takes focus, as `SheenTextField` does,
  so with the keyboard up the boxes no longer end under a page's bottom bar.

## 0.6.14

Every new option below defaults to the look a widget had before.

- `SheenPage.barTitleFit`: `SheenBarTitleFit.fill` stretches the `barTitle` capsule to the bar's 44-point height and
  across the room between the buttons, 10 points from each, with the title centred in it. `SheenBarTitleFit.text`,
  the default, keeps the capsule to its text.
- `SheenPage.aboveTitle`: content above the large title, such as an alert about the page's state. It scrolls with the
  page, and `SheenSpace.l` separates it from the title. The small title in the bar waits until the large title, under
  that content, has scrolled away.
- `SheenListRow.iconShape`: `BoxShape.circle` draws the glyph tile round, such as a done step's check.
  `BoxShape.rectangle`, the default, keeps its 8-point corners.
- `SheenActionBanner.fill`: `SheenBannerFill.muted` draws a note set into the page: flat `surfaceMuted` with no shadow
  in both themes, and with no `padding` given, 16 at the sides and 14 above and below. `SheenBannerFill.card`, the
  default, keeps the card.
- `SheenActionBanner.titleWeight`, such as `SheenWeight.bold` for a note's title. Null keeps semibold.
- `SheenActionBanner.action`: `SheenBannerAction.button` puts the action in a small tonal capsule under the text, 8
  below it, 40 high in a 44-point tap area, as a toast's action. The glyph then centres on the text and the capsule.
  On a muted note, or a card in a sheet, the capsule takes the new `SheenColors.fillTonalOnMuted` (text at 5 % in
  light, as sheen-web's tonal fill; the tonal fill in dark), so it shows on the note. `SheenBannerAction.link`, the
  default, keeps the text link at the end.
- `SheenPrimaryVariant.satin` for `SheenPrimaryButton.variant` and `SheenActionBar.variant`: the calmer accent capsule
  of sheen's web buttons. It has a faint white sheen (10 % at the top, gone at 60 %), a half-point highlight along the
  top edge, a soft rim and an accent shadow (0 6 16 at 24 %), the same in light and dark, and a 16/600 label. In the
  action bar its button stands 48 high, centred in the bar's 72. Alone in the bar, it runs from 22 after the start to
  10 before the end. `SheenGlassStyle.satin(accent:)` holds the recipe. `SheenPrimaryVariant.glass`, the default, keeps
  the glass button, 52 high in the bar.
- `SheenAvatarSize.small` (30) and `SheenAvatarSize.smallOverlap` (8): small faces for `SheenAvatarStack`, so an app
  passes no numbers of its own.
- `SheenSpace.ml`: a 14-point half step between `m` and `l` for dense surfaces. It stays out of `SheenSpace.values`,
  which holds the 4-point grid. `SheenCardInset.tight` pads a dense card with it: 14 at the sides, 12 above and below.
- Icon `warning`: a triangle with an exclamation mark, a stroke glyph drawn like the rest of the set. A danger toast
  takes it with `SheenToast.show(..., icon: SheenIcons.warning)`; its default glyph stays `xCircle`.
- `SheenCodeField.focusNode`: give the field a focus node to move the focus to it yourself, such as back to the first
  empty box when someone sends a code that is too short. The field disposes only of a node it made.
- Five disabled states read `SheenOpacity.disabled` in place of a written 40 %: a menu item, the stepper's buttons, the
  slider, a disabled `SheenIconButton` and the composer's round buttons. They look the same.

## 0.6.13

- `SheenAvatarStack.moreLabel`: a last circle that counts the people the stack leaves out, such as "+4" for six people
  with `max: 3`. The stack then shows `max - 1` faces and the count, in the muted surface colour with secondary text at
  35 % of the circle's size. A screen reader still hears every name. Stacks without it look the same.
- `SheenAvatarStack.overlap`: how far each circle covers the one before it, in points, from 0 to less than `size`.
  Each later circle is drawn on top. Null keeps 0.32 × `size`.
- `SheenActionBanner.padding`: the space inside the card. Null keeps 14 at the start, 12 above and below and 10 at the
  end.
- Icons `van` and `spray` (a spray bottle): stroke glyphs on the 24-point grid, drawn like the rest of the set.
- `SheenSecondaryButton` with no `onPressed` dims to 40 %, as a disabled `SheenPrimaryButton` does. Before, it looked
  enabled and only ignored taps. `SheenOpacity.disabled` holds the 40 % for both buttons.
- `SheenActionBanner.iconStyle`: `SheenBannerIcon.flat` draws the glyph alone, 18 across in the banner's tone and level
  with the top of the title, as a note's info glyph. The action link moves to the top too. `SheenBannerIcon.circle`,
  the default, keeps the soft circle and the centred link.
- `SheenToast.show` takes an action: `actionLabel` and `onAction`, given together, add a small tonal button at the end,
  such as Retry, padded by `SheenButtonInset.toastAction` in a tap area of at least `SheenSpace.hit`. Its tap closes
  the toast and then calls `onAction`, so the action may show a toast of its own. When the message would not fit its
  four lines beside the action, or the action would take more than half the row, as at a large text size, the action
  moves under the message. With a screen reader on, a toast with an action
  stays until you tap it, and the reader hears the message, the action and the new
  `SheenStrings.staysUntilTapped` ("Stays until you tap it"). Toasts without an action look and read the same.
- Flutter 3.47 and later deprecate `package:flutter/material.dart` in favour of `package:material_ui`. sheen still
  supports Flutter 3.41, which has no `material_ui`, so its six Material imports keep the old library and say why. The
  analyzer reports no issues on 3.41 or on 3.50.

## 0.6.12

- `SheenTextField.hint`: a line inside the box under the text, in the secondary text colour, such as why the field
  is asked for ("For receipts and invoices."). Unlike `placeholder` it stays while the field has text. Fields without
  it look the same.
- `SheenLinkText` and `SheenLink`: a paragraph in the secondary text colour with links inside it, such as "Details are
  in the Privacy policy". The text marks each link with its key in braces (`'Details are in the {privacy}.'`), so a
  translation puts the links where its grammar needs them. Links are in the accent text colour and take taps in a box
  at least `SheenSpace.hit` wide and tall around their words without moving the lines apart; the paragraph keeps room
  above its first line and below its last for that box. A screen reader hears each link as a link, with its own
  `semanticLabel` when given.
- `SheenListRow.tone`: an action row, such as Sign out in `SheenTone.danger`. Its title takes the tone's colour and it
  has no chevron. Rows without it look the same.
- `SheenCheck` no longer mirrors its tick right to left. A tick is not a directional glyph, and mirrored it read as a
  chevron in Arabic. The box still sits at the start of the row.

## 0.6.11

- `SheenCodeField` takes Eastern Arabic (٠-٩) and Persian (۰-۹) digits as 0-9, whether they are typed, pasted or
  autofilled. Before, the digits-only filter dropped them, so a code from an Arabic or Persian keyboard or message never
  arrived. `onCompleted` and the controller get the 0-9 code. Other characters are still dropped.
- `SheenPressable` is a semantics node of its own. On a scrolling page (`SheenPage`, a `ListView`) the rows of a
  `SheenListGroup` next to static rows were read as one button with every row's text, so a screen reader could not reach
  a single row. Each tappable row is now its own button with its own label and tap. Nothing changes on screen.
- `SheenWeight` (`regular`, `semibold`, `bold`): the type scale's font weights as tokens, for a text that takes a weight
  of its own, such as `SheenListRow(titleWeight: SheenWeight.semibold)`. The type scale uses them; the values are the
  same.

## 0.6.10

- `SheenCheck`: a check box with its label beside it, for an agreement or an opt-in in a form. The box fills with the
  accent when ticked and its tick mirrors right to left. A tap anywhere on the row asks for the other value. An optional
  `detail` line goes under the label, and an `error` shows in the danger colour with the box outlined in it while
  empty. A screen reader hears one checkbox with the label, detail, error and state. The row is at least `SheenSpace.hit`
  tall, and without `onChanged` it is disabled.
- `SheenPage.barDetail` and `SheenToolbarTitle.detail`: a second line under the bar title in the same capsule, such
  as "Step 2 of 4" under "Checkout". The two lines take the sizes `SheenToolbarSummary` uses, and a screen reader hears
  them as one heading. Pages without it look the same.
- `SheenListRow.titleWeight`: the title's weight, such as semibold for rows that name things rather than settings.
  Rows without it keep the body weight.
- `SheenTextField.textDirection`: the direction of the text and `leading` inside the box, such as left to right for a
  phone number, an e-mail address or a code in a right-to-left language. The label keeps the page's direction. Fields
  without it follow the page, as before.
- `SheenActionBar.value` is optional: without it and without `leading`, the bar holds only its action, which spans
  the bar, for a page whose one action sits on glass at the bottom. Bars with a value look the same.
- `SheenRadius.check`, `SheenRadius.actionBar` and `SheenControlSize` (`check`, `checkOutline`, `checkMark`,
  `actionBarInset`): the check box's and the action bar's sizes as tokens.

## 0.6.9

- `SheenColors.fillTonal`: the fill of tonal controls, `surfaceMuted` in light and white at 8 % in dark.
  `SheenSecondaryButton` and the second action of `SheenAlert` use it instead of a colour of their own. Optional in the
  `SheenColors` constructor: a palette that sets none follows its `surfaceMuted`, also after `copyWith`, so existing
  palettes look and behave as in 0.6.8.
- `SheenButtonInset.secondary` and `.floating`: the padding of the capsule buttons as tokens. The gaps next to their
  icons, and between `SheenTextField.leading` and the text, use `SheenSpace.s`. Nothing moves: the values are the same.
- A `SheenPrimaryButton` with a `subLabel` no longer joins the two lines with a comma for screen readers. The second
  line stays readable on its own, so the platform reads the label and then the second line, once each, in any language.
  Its spinner and icon stay hidden from screen readers, as in 0.6.8.

## 0.6.8

- `SheenPage` keeps clear of the keyboard itself, as a `Scaffold` does: its `bottom` bar sits right on the keyboard
  while it is up, and a focused field scrolls clear of both. Before, a page with no `Scaffold` above it left the bar
  under the keyboard, so a number pad (which has no return key) hid the only way on. A `Scaffold` above the page that
  already avoided the keyboard leaves it nothing to do.
- A screen reader says a button's label once. `SheenPrimaryButton`, `SheenSecondaryButton`, `SheenFloatingButton`,
  `SheenTextLink` and the actions of `SheenAlert` read their visible text a second time in 0.6.7 ("Send code, Send
  code"). A primary button with a `subLabel` reads both lines, once each.

## 0.6.7

- `SheenPage.title` is optional. A page without one, such as a welcome screen whose content is its own heading, starts
  its content at the top, shows no small title in the bar and gives screen readers no empty header. A `subtitle` or a
  `barTitle` still shows without it. The field is now a `String?`, so code that reads `page.title` gets a nullable
  value; every page that passes a title looks and behaves as before.

## 0.6.6

- `SheenTextField.leading`: a fixed piece at the start of the field, before the text, such as a country code or a
  currency. It sits at the start edge, so it moves to the right in a right-to-left language.

## 0.6.5

- `SheenTabItem.selectedIcon`: the selected tab shows it filled and the others show `icon` as an outline, on the full,
  minimized and top bars and on the lifted lens. `icon` has to be a plain stroke name: a `.fill` name stays solid.
- `SheenPage.barTitle`: a short name in a glass capsule in the top bar, always shown and read by screen readers, for a
  page whose large title asks a question.
- `SheenIcons.home`: the outline of `SheenIcons.homeFill`.
- A sheet's title and subtitle wrap instead of cutting off, at any text size, so a long one moves the
  sheet's content down. The header takes half the sheet at most and its text scrolls, so the content and the buttons stay on a short
  sheet.

## 0.6.4

- `SheenTabBar` with `searchVariant: prominent` keeps its glyph readable while `searchActive` is on: in 0.6.3 accent ink
  on accent glass nearly vanished. The active state now shows a ring in the label colour, because the lens barely shows
  on accent glass.
- `SheenTopTabBar.searchIcon` and `searchVariant`, as on `SheenTabBar`.
- Tab glyphs with no filled form show their outline by themselves, on both bars. `SheenTabItem.filled` from 0.6.3 is
  deprecated: it is not needed for those glyphs, and `filled: false` still keeps the outline of a stroke name with both forms, such as `SheenIcons.heart`.
- Corrected from 0.6.3: `SheenStatusScreen.details` takes any widget that sizes itself, list rows included. A widget that
  needs a bounded height, such as `Expanded` or a `ListView`, does not fit there.

## 0.6.3

- `SheenTabBar.searchIcon` and `searchVariant`: the circle beside the tabs can be another action, such as a prominent
  plus, on the full and the minimized bar. The defaults stay a search circle on regular glass.
- `SheenTabItem.filled` (deprecated in 0.6.4): false draws a tab's glyph as an outline.
- `SheenStatusScreen` no longer measures its content, so `details` can hold list rows. The layout is the same: the content a little above the middle, the actions at the bottom, and a scroll when it is too tall.
- `llms.txt` is current again.

## 0.6.2

- `SheenChapterList` shows how long each chapter is on the right ("30 min", "1 h 5 min") and where it starts under
  the title ("From 1:30:00"): a start time alone on the right read as a length ("0:00:00" looked like an empty
  chapter). The new `length` (of the audio the chapters belong to) gives the last chapter its length.
- `formatSheenLength`, and the strings `chapterFrom`, `minutes` and `hoursMinutes` in `SheenMusicStrings`.

## 0.6.1

- `SheenMiniPlayer.onSkipForward` (and `skipForward`): a "forward 30" button in place of next, for long audio.
- `SheenSpeedPicker` lays its speeds out as one row of equal buttons; in a list (which gives its children the full
  width) each speed took a whole line.
- `currentSheenChapter` returns -1 when the position is before the first chapter, so a `SheenChapterList` of another
  part of a book marks no chapter as playing.

## 0.6.0

- **Long audio (audiobooks, podcasts)** in `package:sheen/music.dart`:
  - `SheenTransportControls.onSkipBack` / `onSkipForward` put "back 15" and "forward 30" buttons (`skipBack`,
    `skipForward` set how far) in place of previous and next; `leading` and `trailing` take the places of shuffle and
    repeat, for a speed or sleep timer button. Existing players are unchanged.
  - `SheenSkipButton`: the circular arrow with the seconds inside; media controls keep their direction in right to left.
  - `SheenSeekBar.marks` draws a tick where each chapter starts; `SheenSeekBar.rate` makes the time left follow the
    playback speed.
  - `SheenSpeedPicker` and `formatSheenSpeed` (`1.25×`).
  - `SheenChapter`, `currentSheenChapter` and `SheenChapterList`: the chapter playing in the accent colour, the ones
    heard dimmed, a tap picks one.
  - `SheenResumeCard`: "Continue listening" with the cover, what is left, progress and play.
  - `SheenTag` / `SheenTagRow`: small facts under a row ("Whole book · Ukrainian").
  - `SheenArtwork(book: true)`: a 3:4 book cover with a spine shadow.
  - `SheenMusicStrings`: `skipBack`, `skipForward`, `speed`, `chapters`, `continueListening`.
- Icons: `book`, `bookmark`, `chapters`, `skipBack`, `skipForward`.
- AUTHORS: sheen is made and owned by Danil Martsinkovskii and Roman Chernogorov.

## 0.5.1

- **Loading is shown:** `SheenMiniPlayer`, `SheenTransportControls` and `SheenShareCard` take `loading`; a spinner
  takes the play button's place while the song loads (a tap still pauses).
- `SheenPage.leading`: a control at the top start of a page without a back button (a tab's first page).
- `SheenShareCard` shows when its song is the one playing: `current` puts the title in the accent with small
  playing bars, and with `playing` the button shows pause (and says Pause to screen readers).
- **Reactions the way people expect from Instagram:** `SheenChatBubble.onDoubleTap` (a heart pops over the message),
  `onReact` (a small heart button beside every message, so reacting is discoverable; a long press does the same), and
  `showSheenReactionBar`, which opens the emoji row right above the message (or under it near the top).

## 0.5.0

- New `package:sheen/social.dart`: chat and sharing widgets. `SheenPresenceAvatar` (online dot, playing bars),
  `SheenAvatarStack`, `SheenChatRow`, `SheenUnreadCount`, `SheenRequestCard`, `SheenPresenceStrip`,
  `SheenChatBubble`, `SheenReactions`, `SheenReactionBar`, `SheenTypingIndicator`, `SheenShareCard`,
  `SheenComposer`, `SheenFriendPicker`, `SheenListenTogetherBanner`, with `SheenSocialStrings` / `SheenSocialScope`.
- Filled glyphs `SheenIcons.chatFill` and `SheenIcons.peopleFill`, for a Friends or Messages tab.

## 0.4.3

- No change in behaviour: `SheenReorderList` keeps a callback that newer Flutter deprecates (its replacement does not
  exist in the oldest Flutter sheen supports), with the analyzer told why, so the package scores in full again.

## 0.4.2

- **Sheets from nested navigators:** `showSheenSheet` and `showSheenChoiceSheet` take `useRootNavigator`, as
  `showSheenCustomSheet` does, so a sheet opened inside a tab with its own back stack covers the whole app, tab bar
  included.
- **Icons:** `SheenIcons.musicFill`, `waveform`, `waveformFill`, `library` and `libraryFill`, for the tabs of a music
  app.

## 0.4.1

- Formatting only (`dart format` at 120 columns, as CI checks); no change to the API or to how anything draws.

## 0.4.0

- **Music library:** `import 'package:sheen/music.dart'` for the parts of a music player. `SheenArtwork` (a cover with a
  placeholder), `SheenArtworkGlow` (the cover blurred behind the glass; a flat tint with Reduce Transparency),
  `SheenMiniPlayer` (tap or drag up to open, swipe to change song), `SheenSeekBar` (previews while dragging, reports on
  release, 10-second steps for screen readers) with `formatSheenDuration`, `SheenTransportControls` with
  `SheenRepeatMode`, `SheenTrackRow` with `SheenTrackSave` (save, saving with a ring, saved), `SheenArtworkTile` and
  `SheenShelf`, `SheenLyricsView` with `SheenLyricsLine`, `SheenReorderList`, `SheenBandSlider`, `SheenPlayingBars`,
  and `SheenMusicStrings` / `SheenMusicScope` for the words. In the gallery under Music and in `doc/music.md`.
- **Icons:** `SheenIcons.playFill`, `pauseFill`, `nextFill`, `previousFill`, `shuffle`, `repeat`, `repeatOne`, `lyrics`,
  `queue`, `airplay`, `moon`, `thumbDown`, `versions`, `onDevice`, `music` and `grip`. Media controls do not mirror in
  right-to-left text.

## 0.3.6

- **Struck prices in rows:** `SheenKeyValue(was:)` and `SheenListRow(wasValue:)` strike the usual value under the
  value on a deal, as a hotel room shows it.

## 0.3.5

- **Trip card:** the title takes up to two lines (cruise names are long); `heightFor` counts both.

## 0.3.4

- **Trip card:** the tag (a cruise line, "Guaranteed") moves to the photo's foot, bottom start, where a long name has
  the whole width; the top start is the deal badge's alone, as on `SheenPremiumCard`.

## 0.3.3

- **Trip deals as hotel deals:** `SheenTripCard`'s `deal` badge sits top start, as on `SheenPremiumCard`, with the
  tag after it; `wasLabel` says the struck price to a screen reader ("was AED 3,159").

## 0.3.2

- **Deals on trips:** `SheenTripCard` takes `deal` (a badge on the photo, top end, such as "−5%"), `wasPrice` (the
  usual price struck through under the price) and `dealNote` ("until 31 Oct"), as `SheenPremiumCard` does.
  `SheenTripCard.heightFor(scaler, note: true)` makes room for the deal's line in a row with a card on a deal.

## 0.3.1

- **Right to left:** `sheenTextDirectionOf(text)`, the direction a text reads in from its first letter.
  `SheenTripCard` draws its title and eyebrow in their own direction, so an English title in an Arabic app reads
  "9-day Greek Isles" and is cut at its end; `SheenKeyValueCard` does the same for each label and value ("965 ft").
- **Fix:** `SheenTripCard` keeps each line at the height `heightFor` counts whatever font draws it; Arabic text no
  longer overflowed the card by a pixel.

## 0.3.0

- **Tours and cruises:** `SheenTripCard` (a carousel card the size of `SheenPremiumCard`, with a tag, an eyebrow,
  facts and a price from), `SheenTripTag`, `SheenItinerary` with `SheenItineraryStop` (days or ports on a line of
  numbered dots; quiet stops for days at sea) and `SheenTripIcon`. In the gallery under Travel → Tours & cruises and in
  `doc/travel.md`.
- **Icons:** `SheenIcons.ship`.

## 0.2.5

- **pub.dev:** ten screenshots, the most pub.dev shows (0.2.4 listed eleven and lost the screenshots check). The
  foundation screenshot stays in `doc/foundation.md`.

## 0.2.4

- **Docs:** deals in the gallery (Travel → On a deal), a new screenshot on pub.dev and in the README, a deals section
  in `doc/travel.md` with code, and `SheenDealBadge`/`SheenWasPrice` in the widget list. No change in behaviour.

## 0.2.3

- **Hotel card on a deal:** the struck total moves from the name's line to the line under the total, beside the
  headline. On a phone the name had been cut to a few letters ("Palace Dow…").

## 0.2.2

- `lib/src/travel/cards.dart` formatted with `dart format`, so the package gets its full pub.dev points again. No
  change in behaviour.

## 0.2.1

- **Premium card on a deal:** the struck total moves from the price line to the deal's line under it, before the note
  ("~~AED 1,210.21~~  Ends 12 Oct"). The price line keeps its nights label whole; before, the struck total pushed it
  out ("1 ni…"). Give the row `heightFor(scaler, note: true)` when a card has `wasTotal` or `dealNote`.

## 0.2.0

- **Deals:** `SheenDealBadge` is a red capsule for a deal's words, such as "−15%". The fill is deeper in dark themes, so
  the white words keep their contrast. `SheenWasPrice` is the price before a deal, struck through.
- `SheenHotelCard` and `SheenPremiumCard` take `deal` (the badge on the photo), `wasTotal` (struck next to the total),
  `wasLabel` (how a screen reader says it, such as "was AED 1,422") and `dealNote` (a line such as "Ends Sun 18 Oct").
  `SheenPremiumCard.heightFor` takes `note: true` for a row whose cards have that line. `SheenPriceBlock` takes
  `wasTotal`. Without them, every card looks and reads as before.

## 0.1.4

- **Score line on narrow cards:** on a `SheenHotelCard` the board ("Room only") moves under the score and its words when
  both do not fit on one line. Before, the two halved the line, so on phones about 400 points wide the words were cut
  ("Wonderful · 87% rec…"). With room for both, the board stays at the end of the score's line as before.

## 0.1.3

- **Scores for screen readers:** `SheenHotelCard` and `SheenPremiumCard` take a `scoreLabel`, the way a screen reader
  says the score, such as "Guest score 4.4 out of 5". The badge still shows the number alone. Without a `scoreLabel`
  the card reads the score as before.

## 0.1.2

- **Fields over a bottom bar:** a `SheenTextField` or `SheenPasswordField` that takes focus low on a `SheenPage` with a
  bottom bar now scrolls clear of the bar when the keyboard comes up; before, it stopped under the bar. The new
  `SheenBottomBarSpace` says how much of a scroll view a floating bar covers. `SheenPage` provides one for its own bar;
  wrap your scroll view in one when you float a bar over it yourself.

## 0.1.1

Fixes found while moving the first app onto sheen.

- **Sheets** give their content a transparent `Material`, as Flutter's bottom sheet does. An app's own Material widgets
  in a sheet (a `TextField`, a `Slider`) no longer fail with "No Material widget found". The text style from above the
  sheet stays, so sheen's type still wins over Material's.
- **Toasts** set their own text style. A toast shown from a context outside a `SheenScope` (an overlay above the app's
  pages) no longer draws its text in Flutter's error style, the yellow underline.
- **Type** pins the leading distribution (even, as Material 3) in every style, as it already pinned letter spacing and
  line height. Text now sits in the same place under a Material ancestor and without one; before, text in a sheet
  sat about 1 pt lower than the same text on a page. Goldens are updated for this sub-pixel shift.

## 0.1.0

First release.

- **Foundation:** `SheenScope`, a theme built from one accent (`SheenThemeData.light` / `.dark`), colour, type, glass
  and lens tokens, spacing, radii and layout widths, `SheenStrings` for the few built-in words, `SheenTone`, and 82
  icons (`SheenIcon`, `SheenIcons`).
- **Glass:** `SheenGlass` in regular, clear and prominent kinds with one shared backdrop per scope, and `SheenLens`.
  High contrast and `reduceTransparency` make glass opaque.
- **Motion:** springs (`SheenMotion`), `SheenPressable`, `SheenEntrance`, `SheenPhotoHero` and `SheenRollingDigits`;
  Reduce Motion turns movement into fades.
- **Buttons, navigation, inputs, selection, sheets, feedback, content and layout:** 80+ widgets, among them the
  floating tab bar, toolbars, an action bar, text, password, search and one-time-code fields, a date-range picker, a
  range histogram, choice sheets, a glass menu, sheets with two heights, alerts, toasts, skeletons, empty states,
  status screens, accordions, a card swiper and `SheenPage` with a large title.
- **Travel** (`package:sheen/travel.dart`): hotel, featured and city cards, price blocks, cancellation lines, score
  badges and map price pins, as widgets and as bitmaps for native map markers.
- A gallery app in `example/` and a [live demo](https://marzipane.github.io/sheen/).
