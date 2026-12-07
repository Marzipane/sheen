# Sheets

`showSheenSheet` opens a sheet with two heights, a grabber and a header; `showSheenCustomSheet` lets you draw the
whole surface. `showSheenDateSheet` picks a date on wheels, `showSheenDocumentSheet` shows long text, and
`SheenFormSheet` turns a page into a centred card on tablets. `showSheenConfirmSheet` asks before an action, with a
primary button over a secondary one.

A sheet's header can leave out its close button (`close: SheenSheetClose.none`) and set its title at the start
(`titleAlign: SheenSheetTitleAlign.start`). `SheenSheetBody.footerButtons` puts buttons of the same width at its foot,
such as Clear all and Show 9 results under a list of filters. `showSheenConfirmSheet(primaryTone: SheenTone.danger)`
makes its primary button red, for an action that can't be undone.

![A sheet](https://raw.githubusercontent.com/Marzipane/sheen/main/doc/screenshots/05-sheet.webp)
