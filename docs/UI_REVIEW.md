# Child-board UI review

Verified against the actual optimized Flutter browser build in isolated Chrome, at 1024×768 and 390×844. These screenshots show the application, not mockups.

## Try it

1. Open http://127.0.0.1:8080 on the computer running the preview.
2. Tap **Mən**. The **Get** card now shows **gedirəm**. Tap it.
3. Tap the four-square button beside the category tabs. Choose **Yerlər**.
4. Tap the house card, now labelled **evə**. The sentence bar reads **Mən evə gedirəm**.
5. Tap **Səsləndir** to play the three recordings in sentence order.
6. Hold **Ev** to see **Hal**, **Cəm**, **Mənsubiyyət**, **Şəxs** and **İnkar**. Hold **Get** to see **Şəxs**, **Zaman**, **İnkar** and **Əmr**. Scroll the form list; swipe the group tabs if needed. Tap a form to add it, or its play icon to hear it first.
7. The backspace icon removes the last tapped word, even when grammar reordered the sentence. The bin clears the sentence. The gear opens staff settings.

## Findings and fixes

- The development preview could remain blank during loading. The review now uses an optimized build with local CanvasKit, an Azerbaijani startup indicator and retry on startup failure.
- Phone category tabs hid later categories. A permanent category-menu button now exposes all seven categories.
- Long-press forms were undiscoverable. The board now displays **Başqa forma üçün kartı basılı saxlayın.**, with a corresponding accessibility hint.
- Single-word labels could break in the middle on narrow core cards. They now scale down to stay on one line.

## Evidence

- 475 Flutter tests pass, including selecting an offscreen category using the phone category menu.
- Four browser audio tests pass. Real UI sentence playback completed with the exact Mən, evə and gedirəm assets in order and no playback errors.
- Real phone clicks verified contextual labels, category selection, noun and verb form sheets, undo and clear. Desktop clicks verified the same sentence construction and noun sheet.
- The release web build succeeds. Analyzer reports existing warnings/information, with no errors.

| Board | Sentence |
| --- | --- |
| ![Phone board](screenshots/board-phone.png) | ![Sentence](screenshots/sentence-phone.png) |

![Noun forms](screenshots/noun-forms-phone.png)

![Verb forms](screenshots/verb-forms-phone.png)

## Preview limits

Refreshing resets the browser preview database. Custom file media, recording and backup/restore require native-device validation. Browser checks confirm decoding and playback completion; a speaker should still review pronunciation and listen on the intended devices.

Build and serve instructions: [web preview](../app/web/README.md).
