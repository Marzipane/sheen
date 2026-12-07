# Buttons

`SheenPrimaryButton` for the one main action, `SheenSecondaryButton` beside it, `SheenFloatingButton` over content,
`SheenTextLink` for light actions, `SheenIconButton` and `SheenButtonGroup` on bars, `SheenButtonRow` for buttons side by
side under a card. Icon-only buttons require a label for screen readers. `SheenDisabled` dims an action that can't be
used for now, such as a list row while the app is offline, and takes its taps and focus away.
`SheenPrimaryButton.hold` acts only after the finger stays down for its `holdDuration`, for an action a stray tap
must not start; `SheenPressable.holdDuration` gives any pressable the same wait before `onLongPress`. TalkBack reads
`SheenStrings.holdHint` with its long-press action; VoiceOver and the web read the whole sentence in
`SheenStrings.holdInstruction` after the label (`SheenPressable.longPressInstruction` for any pressable).
