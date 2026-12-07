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
