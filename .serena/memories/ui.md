# Look and behaviour

Decided by the user. The current screens, sizes and colors are in `docs/visual-design.md`.

## Style

- One component per job: the same kind of button, sheet, date tile and segmented bar everywhere. A small change of look to reuse one is fine; a bigger one is designed first (user choice).
- Minimal and delicate: neutral surfaces, thin hairlines, outlined Material icons, system font at default weight (only the heading of an account page is heavier), no shadows, no ripple.
- Plain grey surfaces and text for about 90% of the screen, charcoal in dark, never tinted blue: the user found a blue screen with a blue accent too blue. The accent is one shade, exactly the same in both themes and the same blue as the user's app Pouch (user choice). It is only for what is selected, progress bars, outlines and the main action. Text on it is white in both themes. It is never used for text or thin icons: text buttons, links and the selected bottom tab take the normal text color (user choice). The bottom bar has the shade of the cards, not of the screen (user choice).
- Apart from the accent, a color on a dark layer is always a lighter shade, and on a light layer a darker one (user rule).
- Few colors (user rule): no new color for something used in one or two places. Reuse one that is there.
- Every color has a meaning. The colors are lively but not too much. The four statuses must be easy to tell apart in both themes: Done is a proper green and Failed a proper red (user rule), Pending is amber, Skipped is violet, as blue is the accent. Shapes with no text use a brighter shade than text, as they need only 3:1. Selection also has a fill, an outline or a shape.
- Contrast comes before an exact shade: text 4.5:1, disabled text included, outlines 3:1, in both themes.
- Forms use our own rows, dropdowns and chips. The time picker is the only Material one.
- A row never cuts its text. A value that does not fit beside its label goes under it, a very long email at normal text size too (user choice). Rows that fit stay on one line.
- One date picker for the whole app, always in the order year, month, day.
- Icons come from the Material set. Never draw one. Only the app icon is drawn: a white repeat arrow with a check on the blue accent, "do it again, and done". Its message must be simple to understand at once.
- One corner for the whole app, the same on buttons, fields, cards, dialogs and chips (user rule). Circles stay circles. A new shape takes the shared corner, never its own number.
- The button of an account page has the size of every other main button (user choice).
- Motion is light: things fade or slide, nothing plays on its own, except the animation of the first download (user choice). That screen shows a cloud a bit larger than the phone, both drawn in one thin line, as the Material icons looked bulky (user choice), with lines running down and no sample items or categories, as nobody knows yet what the account has (user choice).
- Every tap and every swipe that takes a step vibrates lightly, always the same way. A switch in Settings turns it off (on by default). The Material time picker vibrates on its own, and Flutter has no option to stop it.
- A swipe sideways does what the arrows do: over a month or year title everywhere, and over the date picker, the yearly date, Calendar and Statistics. On Plans a swipe below the title changes the tab. Rows on Today keep swipe to delete and edit, so a swipe there never changes the day.
- A disabled button always shows its reason in one quiet line.

## Theme

- Dark, Light or System, with System as default. It is read before the first frame, so the wrong theme never shows.

## Google Play screenshots

- A mix of light and dark, in high resolution. Drawn by `mobile/tool/play_store_images.dart` from the real screens. Captures from a phone only if that cannot do it.

## Screens

- Bottom bar: Today, Plans, Settings.
- With no internet, one general line stays under the bottom bar and at the foot of the account pages, until it is back. It names no features (user choice).
- Today shows the days of one month, with the month selector of Plans above them. The selector, the dates and the items scroll as one page. The current month opens on today, every other month on its first day.
- A tap on the status disc on Today marks the item done, and a done one pending again. A numeric item opens the number dialog. Skip and Fail stay in the sheet, as choices beside Pending and Done.
- When nothing is left today, one quiet line says "All done for today". No badges or praise beyond that.
- Pending is a grey clock on Today and amber on every other screen.
- On Today, items with a result or a met goal go to the bottom, so what is left stays on top.
- The time of an item on Today turns amber within 30 minutes of it and red after that, while it is pending. A missed time of a past day is red too (user choice), except for some days per period, where a single day is never missed.
- A category is always an icon on a solid tile of its color: a white icon on a dark color, a dark icon on a light color. This holds for custom colors too.
- The create form is a full screen. Rarely used fields are under "Advanced options".
- Leaving a form with changes asks first.
- A number changes in one place only: the dialog behind the number.
- Statistics has one bar that drives all cards except "All time", and it scrolls with the page.
- Months ahead can be opened on Today and Plans, as an item can start in a later month. A Plans card has only the Edit icon there, and no streak, score or count.
- A Plans card of an item that has not started says when it starts, in place of its numbers.
- Months and years before the start of an item can be opened, with a note that says when it started.
- Settings order: Account first, then General, Notifications, Appearance, Privacy, About, and Log out as the last row.
- Settings opens only Log in. Reset password opens from there, and back leads there. Sign up goes through the paywall.
- Account pages look like the ones of well-known apps, by a picture the user gave: a big medium-weight heading, one line of text, outlined fields with the error in red under them, a wide button right under the fields, links below. No rows as in Settings: the user refused them.
- The security check (Turnstile) is on the page, in the place of the Log in, Sign up or other button. The button shows only after the check is passed. Never in a sheet (user choice).
- Account details is one page: name and email are changed separately, the password in its own section with a confirmation, Delete account at the end.
