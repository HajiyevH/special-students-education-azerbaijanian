# Autism AAC Education App (Azerbaijani) — MVP Specification


## Current implementation contract (October 2026)

This section resolves older wording elsewhere in this document.

- Startup opens `MainAacScreen`, the unified child board, after seeding. It does not require a separate category-home step.
- The sentence window contains words tapped from the board, ordered into Azerbaijani SOV. There is no base-phrase dropdown. Old base-phrase settings are retained for compatibility only.
- Present adjective predicates automatically agree with one explicit subject: a personal pronoun (mən, sən, o, biz, siz, onlar) or a noun subject carrying person/number metadata. This applies to one unbound bare adjective with no noun object, verb, question or negation; optional adverbs are allowed. Attributive adjectives and ambiguous clauses remain unchanged. Base action cards automatically become present-tense statements with one explicit subject; no-subject cards keep their original command/label. Noun subjects use their grammatical person/number metadata. Explicit tense choices are preserved. With one motion verb (getmək/gəlmək) and one bare reviewed place complement, the app automatically selects Azerbaijani dative destination case: Mən + Ev + Get → Mən evə gedirəm. This also applies to commands and explicitly selected verb tenses. Explicit noun cases and ambiguous complements remain unchanged; arbitrary verb-specific case inference remains future work.
- The vocabulary-wide form picker generates explicit verb tenses/persons/negatives/commands, noun cases/plurals/possessives/nominal predicates, pronoun cases, question-pronoun cases and negative predicate forms. Generated text works on existing installations; stored forms/audio take precedence. See [WORD_FORMS.md](WORD_FORMS.md) for rules and approved automatic behavior. The seed currently contains 2,426 form entries. Staff can supply grammatical roots; new irregular words need review.
- Changed predicates require exact whole-word audio from stored person variations. Bare-adjective audio remains tap feedback only. Sentence playback is blocked with an Azerbaijani message if the inflected predicate has no audio. Bundled ElevenLabs audio covers every starter label and stored form (2,080 distinct clips). Local preparation trims boundary silence with speech margins and matches clip volume levels; playback remains offline.
- Unbound modifiers precede the first direct object (or the first indirect object if there is no direct object). Explicit `modifies` targets take precedence.
- Child-board labels preview the form that tapping each card would add in the current context (Mən → gedirəm; Get → evə). Symbols and positions stay stable, taps retain raw base words, and undo/clear restore base labels. Tap feedback uses the exact displayed form audio when changed. The starter core begins with Mən, Sən, Get, İstəyirəm, Ver and Kömək et so key sentence-building cards are visible on small screens.
- The board keeps core vocabulary accessible, uses role colors consistently, adapts to short landscape screens, and respects label/animation settings. Readable touch targets constrain the number of columns on small screens.
- “Daha çox” appears only if L2 category words exist. Hidden, core, and Storage words are excluded from the fringe grid.
- The starter pack has 104 cards, including 38 core words, seven fringe categories, and a management category for core words. Both seed copies must match. Media is optional: missing starter media is cleared without dropping vocabulary. Starter imports are transactional. Siz and Onlar use the existing group pictogram with distinct labels.
- Staff can edit word type, grammar role, core status, and vocabulary level. Existing metadata survives ordinary label/media edits. One UUID identifies a new card and all its media.
- Backup v2 preserves card metadata, grammar variations, all settings, and media. Legacy v1 backups are accepted with defaults for fields they never stored. Legacy grid values are clamped to the current 2–6 column range.
- Restore validates paths, references, and data before changes. SQL and staged media swaps roll back on handled failures. This is not a crash-recovery guarantee across abrupt process termination; restoring interrupted staging after a power loss remains future work.
- Schema v5 rebuilds the card table to repair older non-null category constraints without losing cards. Card/category deletion also removes associated grammar variations.
- ElevenLabs generates reviewed bundled audio during development, using Azerbaijani-capable `eleven_v3`. The app has no ElevenLabs credentials, runtime TTS, or network dependency. Generating starter assets is allowed; runtime TTS remains out of scope.
- Existing customized installations are not overwritten by changed starter content. Test starter changes on a fresh test database; never reset a user's database to apply new assets.

Azerbaijani examples: “Mən alma istəyirəm”, “Su ver”, “Böyük alma istəyirəm”. Imperative verb cards use forms such as “Ver”, “Gəl”, “Ye”, “İç”, and “Danış”, rather than infinitives.

Language references: [AX Azerbaijani grammar](https://docs.ax-semantics.com/reference/language_reference/azerbaijani.html), [Khazar University Azerbaijani curriculum](https://khazar.org/uploads/files/azelang_depart/Azerbaijani_Language%20_for_Foreigners_Vefa_Aslanova.pdf).

## 1. Purpose
Build an offline-first AAC-style mobile app for Azerbaijani-speaking autistic children used in schools/therapy centers:
- tap picture/symbol -> play Azerbaijani audio
- build grammatically correct phrases -> speak phrase
- Azerbaijani linguistic engine handles SOV word order, vowel harmony, and agglutination automatically

MVP must work 100% offline after install. No accounts, no backend required.

This MVP is designed to scale later to:
- organizations (schools/centers)
- license keys / subscriptions
- cloud sync and content packs

## 2. Target Users & Roles
### Primary: Schools / therapy centers
- therapists/teachers configure content in Parent/Admin Mode
- children use Child Mode during sessions

### Roles
#### Child Mode (default)
- simple, calm UI
- large buttons, minimal motion
- no text required to use, but label can be shown

#### Staff Mode (Admin Mode)
- manage cards/categories
- record audio in Azerbaijani
- hide/show cards for different sessions
- backup/restore to move configs between devices

No PIN for MVP.

## 3. Platforms & Tech
- Platforms: Android + iOS
- Framework: Flutter
- Local persistence: SQLite (via Drift) OR Isar (choose one; default: Drift/SQLite)
- Media storage: local files in app documents directory
- Offline-first: no network dependency
- Accessibility: large touch targets, clear contrast, no flashing elements

## 4. MVP Scope (Must Have)
### Functional Requirements
1) Categories screen (Home)
2) Category board (grid of cards) with Crescendo vocabulary model
3) Tap card -> plays Azerbaijani audio + adds word to sentence
4) Sentence bar (Proloquo2Go-style message window):
   - No base phrase dropdown — all words (including verbs) tapped from the grid
   - Azerbaijani linguistic engine auto-reorders words into SOV word order
   - Fitzgerald Key color-coded token chips by grammar role
   - Long-press any card → grammar pop-up with verb tenses, noun cases
   - Speak button plays audio sequence in correct SOV order
   - Clear + Backspace supported
5) Crescendo Vocabulary Model:
   - Core words (L1): Always visible on main screen (pronouns, verbs, social words)
   - Fringe words (L1): Category-specific, always visible
   - Fringe words (L2): Behind “Daha çox” (More) button
   - Storage: Admin-only, hidden from child mode
6) Admin Mode (no PIN):
   - Add/edit card: label_az, image, audio recording, word type, grammar role, priority
   - Hide/unhide cards
   - Reorder categories and cards (simple up/down or drag)
   - Manage grammar variations (verb tenses, noun cases)
7) Backup/Restore:
   - export all data + media as a single file (zip)
   - import restores full state

### Non-Functional Requirements
- Works offline after install (no login)
- Fast startup (<2s on mid-range Android)
- Reliable audio playback, zero-crash priority
- Privacy by default: nothing leaves the device in MVP

## 5. Out of Scope (Not MVP)
- Text-to-Speech generation (TTS)
- Cloud sync / backend / auth
- Enterprise licensing/subscriptions
- Advanced learning games, analytics dashboards
- AI recommendations

## 6. UX Requirements
- Default grid size: 3 columns (configurable: 2-6 via settings slider)
- Card tap feedback: 250ms border glow + subtle scale (1.02x) + immediate audio
- Do NOT randomize card positions
- Calm UI: minimal animations, no background music
- Always-visible sentence bar on category screen (Proloquo2Go-style message window)
- CoreWordGrid always visible above category content
- Fitzgerald Key color coding on all word tiles and sentence token chips

### Fitzgerald Key Color System
Words are color-coded by grammar role following the Fitzgerald Key standard:
| Role | Color | Example |
|------|-------|---------|
| Nouns / Direct Object | Gold (#FFA000) | alma, su, kitab |
| Verbs | Green (#4CAF50) | getmək, istəmək |
| Modifiers / Adjectives | Blue (#2196F3) | böyük, kiçik |
| Subjects / Pronouns | Yellow (#FBC02D) | mən, sən, o |
| Social words | Pink (#E91E63) | salam, sağol |
| Question words | Purple (#9C27B0) | nə, kim, harada |
| Adverbs | Teal (#00897B) | tez, sabah |
| Negation | Soft Red (#E57373) | deyil, yox |
| Indirect Object | Light Orange (#FF8A65) | mənə |

### Crescendo Vocabulary Model
The app uses a tiered vocabulary system inspired by the Crescendo model:

**Priority Tiers:**
| Tier | Visibility | Description |
|------|-----------|-------------|
| L1 (Level 1) | Always visible | High-frequency core words and primary fringe words |
| L2 (Level 2) | Behind "Daha çox" button | Additional fringe words revealed on demand |
| Storage | Admin-only | Words hidden from child mode, managed via admin dashboard |

**Word Classification:**
- **Core words** (`isCore: true`): Cross-category, always visible on main screen (pronouns, common verbs, social words, question words)
- **Fringe words** (`isCore: false`): Category-specific vocabulary (food items, feelings, places, etc.)

### Grammar Pop-ups
Long-pressing any card triggers a modal bottom sheet showing grammar variations:
- **Verb tenses**: Present (gedir), Past (getdi), Future (gedəcək), Imperative (get)
- **Noun cases**: Nominative (alma), Accusative (almanı), Dative (almaya), Locative (almada)
- **Negation**: getmir, istəmir
- **Plural**: almalar, kitablar

Each variation can have its own audio recording. Tapping a variation adds it to the sentence bar with the inflected form.

## 6.1. Azerbaijani Linguistic Engine

The app includes a domain-level linguistic engine for constructing grammatically correct Azerbaijani sentences:

### SOV Word Order
Azerbaijani follows strict Subject-Object-Verb word order. The engine automatically reorders tapped words:

**Position hierarchy:**
1. Subject (Kim?) — Mən, Sən, O
2. Adverb (Nə vaxt? Necə?) — Tez, Sabah
3. Indirect Object (Kimə?) — Mənə
4. Direct Object (Nəyi?) — Alma, Su
5. Question word — Nə, Kim
6. Negation — Deyil, Yox
7. Verb (ALWAYS LAST) — İstəyirəm, Gedirəm

**Examples:**
- Child taps: [İstəyirəm] [Alma] → Engine produces: "Alma istəyirəm" (SOV)
- Child taps: [Mən] [Alma] [İstəyirəm] → Engine produces: "Mən alma istəyirəm" (SOV)
- Child taps: [Su] [Ver] → Engine produces: "Su ver" (OV, subject implicit)

### Vowel Harmony
The engine classifies words by their last vowel and selects correct suffix variants:
- **Hard vowels (back):** a, ı, o, u
- **Soft vowels (front):** e, ə, i, ö, ü
- Suffix pairs follow harmony: -lar/-lər, -da/-də, -dan/-dən

### Agglutination / Suffix System
Supported suffix operations:
| Operation | Hard variant | Soft variant | Example |
|-----------|-------------|-------------|---------|
| Plural | -lar | -lər | almalar, kitablar |
| Accusative | -(n)ı/u | -(n)i/ü | almanı, kitabı |
| Dative | -(y)a | -(y)ə | almaya, məktəbə |
| Locative | -da | -də | almada, evdə |
| Ablative | -dan | -dən | almadan, evdən |
| Instrumental | -la | -lə | qələmlə |
| Negation (verb) | -ma + m | -mə + m | getmir, istəmir |

### Sentence Building Flow
1. Child taps words from CoreWordGrid or FringeWordGrid
2. Each word carries a `GrammarRole` (verb, directObject, subject, etc.)
3. `SentenceBuilder` collects tapped words as `WordToken` objects
4. `AzLinguisticEngine` orchestrates: reorder → (future: apply suffixes) → build display text
5. `SentenceBar` displays SOV-ordered tokens with Fitzgerald Key colors
6. Speak button plays audio URIs in correct SOV order

## 7. Content (Symbols & Starter Vocabulary)
### Image source
- Use open symbol libraries (e.g., ARASAAC/OpenSymbols) for bundled starter symbols.
- Allow admins to add their own photos from gallery/camera.

### Starter content included at install
- 7 categories:
  - Food
  - Drinks
  - Toys
  - Actions
  - Feelings
  - People
  - Places
- ~70 cards (10 per category) minimum:
  - include core communication concepts in Azerbaijani:
    - more / help / stop / go / finished / yes / no / want
  - plus common nouns/actions for school sessions

Notes:
- MVP ships with symbols but audio may be provided via staff recording if full audio pack is not ready.
- The two base phrases must have bundled audio (at minimum).

## 8. Data Model (Local)
Use UUIDs for IDs. Store timestamps as ISO strings.

### Category
- id: string (uuid)
- name_az: string
- sort_order: int
- is_hidden: bool
- created_at: string (iso)
- updated_at: string (iso)

### Card
- id: string (uuid)
- category_id: string (uuid, nullable for core words)
- label_az: string
- image_uri: string  // local file path OR bundled asset key
- audio_uri: string  // local file path OR bundled asset key (or empty if not set)
- is_hidden: bool
- sort_order: int
- word_type: string  // noun, verb, adjective, pronoun, social, question, core (Fitzgerald Key)
- is_core: bool  // true = always visible cross-category core word
- priority_level: string  // level1, level2, storage (Crescendo model)
- grammar_role: string  // subject, directObject, indirectObject, verb, modifier, adverb, question, negation, social
- root_form: string (nullable)  // base form for grammar variation lookup
- created_at: string (iso)
- updated_at: string (iso)

### GrammarVariation
- id: string (uuid)
- word_id: string (uuid, references Card)
- form: string  // inflected form, e.g., "getdi"
- label: string  // display label, e.g., "Keçmiş zaman"
- grammar_type: string  // tense, case_, plural, possessive, person, negative, imperative
- audio_uri: string (nullable)  // audio for the inflected form
- sort_order: int

### AppSettings
- grid_size: int  // 2-6 (columns, default 3)
- animations_enabled: bool
- language_mode: string ("az")
- base_phrase_1_text: string ("İstəyirəm")
- base_phrase_1_audio_uri: string (bundled)
- base_phrase_2_text: string ("Mənə kömək et")
- base_phrase_2_audio_uri: string (bundled)

### Runtime-only State (not persisted)
#### WordToken
- text: string  // display text
- role: GrammarRole  // subject, directObject, verb, etc.
- audio_uri: string (nullable)
- modifies: string (nullable)  // for adjectives: text of the noun they modify

#### SentenceResult
- display_text: string  // full grammatically correct sentence
- ordered_tokens: List<WordToken>  // tokens in SOV order
- audio_uris: List<string>  // audio URIs in playback order
- explanation: string  // brief explanation of transformations applied

## 9. Local Media Storage
Store media in app documents directory.

Naming conventions:
- images/{cardId}.jpg
- audio/{cardId}.m4a

Overwriting rules:
- if admin re-records audio or replaces image, overwrite same file name.

## 10. Data Flow
### Startup
1) open DB
2) if first run OR DB empty:
   - import seed data from /data/seed.json into DB
3) load categories ordered by sort_order
4) load cards for selected category
5) render UI

### Tap-to-speak
- UI -> CardRepository.get(cardId)
- AudioService.play(card.audio_uri)
- UI shows tap highlight

If audio_uri missing:
- show non-blocking message “Səs yoxdur”
- do not crash

### Phrase building
- Tapping cards adds WordTokens to SentenceBuilder
- Each token carries text, GrammarRole, and optional audio URI
- AzLinguisticEngine.process() reorders tokens into SOV order
- SentenceBar displays reordered tokens with Fitzgerald Key color coding
- Long-press a card → GrammarPopup shows available variations (tenses, cases)
- Selecting a variation adds the inflected form to the sentence

### Phrase speak
- SentenceBuilder.getAudioSequence() returns audio URIs in correct SOV order
- AudioService.playSequence(uris) plays sequentially (playlist)
- No base phrase selection — verbs are tapped from the grid like any word

### Add/Edit Card (Admin)
- select image -> FileService.saveImage(cardId) -> image_uri saved
- record audio -> FileService.saveAudio(cardId) -> audio_uri saved
- DB upsert card

### Backup/Restore
Export:
- JSON dump of DB tables: categories, cards, app_settings
- include all referenced media files
- package as zip

Import:
- unzip into app storage
- replace DB + media atomically
- on failure, do not corrupt existing installation

## 11. Screens

### 11.0 SplashScreen (Startup)
- Purpose: Initialize app, open DB, seed if first run
- Shows: App logo/name briefly
- Behavior:
  1. Open database connection
  2. Check if categories exist; if not, import seed data
  3. Load AppSettings
  4. Navigate to HomeScreen
- Duration: <2 seconds target

### 11.1 HomeScreen (Categories)
- Purpose: Entry point for Child Mode; category selection
- Layout:
  - Grid of large category tiles (responsive: 2-3 columns)
  - Each tile shows: category icon/image + name_az
  - Hidden categories not shown in Child Mode
- Navigation:
  - Tap category tile → CategoryScreen (Board)
  - Admin button (gear icon, top-right) → AdminDashboard
- Empty state: "Kateqoriya yoxdur" if all hidden

### 11.2 CategoryScreen (Board)
- Purpose: Main communication interface; tap cards to speak
- Layout (top to bottom):
  1. **Back button** (top-left) → returns to HomeScreen
  2. **SentenceBar** (sticky top, Proloquo2Go-style message window):
     - No base phrase dropdown — all words tapped from grid
     - Token chips row (horizontally scrollable) with Fitzgerald Key colors
     - Action buttons: Speak (🔊), Backspace (⌫), Clear (🗑)
     - Tap entire token area to speak
  3. **CoreWordGrid** (always visible, 4-6 columns):
     - Core words at L1 priority (pronouns, verbs, social words)
     - Color-coded by grammar role using Fitzgerald Key
     - Long-press → grammar pop-up with variations
  4. **CategoryTabBar** (horizontal scrollable):
     - Category chips with icon + name
     - Selected category highlighted with primary color
  5. **FringeWordGrid** (scrollable):
     - L1 fringe words visible immediately
     - "Daha çox" (More) button reveals L2 words
     - Grid size from AppSettings (2-6 columns)
     - Each card: image + label_az + Fitzgerald Key border color
     - Hidden/storage cards not rendered
- Interactions:
  - Tap card → play audio immediately + add word to sentence bar
  - Long-press card → GrammarPopup (bottom sheet with verb tenses, noun cases)
  - Selecting a grammar variation → adds inflected form to sentence
  - Engine auto-reorders sentence into SOV word order
  - Tap Speak → AudioService.playSequence(SOV-ordered audio URIs)
  - Tap Clear → remove all tokens
  - Tap Backspace → remove last token
- Empty state: "Bu kateqoriyada söz yoxdur"

### 11.3 AdminDashboard
- Purpose: Central hub for all admin functions
- Layout: List/grid of admin options:
  - **Cards** → CardListScreen
  - **Categories** → CategoryListScreen
  - **Backup & Restore** → BackupRestoreScreen
  - **Settings** → SettingsScreen
- Navigation: Back button → HomeScreen

### 11.4 CategoryListScreen (Admin)
- Purpose: Manage categories (add, edit, reorder, hide)
- Layout:
  - Reorderable list of categories
  - Each row: drag handle, category name, edit button, visibility toggle
  - FAB: Add new category
- Actions:
  - Drag to reorder → updates sort_order
  - Edit → inline edit or modal for name_az
  - Toggle visibility → updates is_hidden
  - Add → create new category with default name

### 11.5 CardListScreen (Admin)
- Purpose: Browse and manage all cards
- Layout:
  - Category filter dropdown (top)
  - List/grid of cards in selected category
  - Each card: thumbnail, label_az, edit button
  - FAB: Add new card
- Actions:
  - Tap card → CardEditorScreen (edit mode)
  - FAB → CardEditorScreen (create mode)

### 11.6 CardEditorScreen
- Purpose: Create or edit a single card
- Layout (scrollable form):
  1. **Category selector** (dropdown)
  2. **Label** text field (label_az)
  3. **Image section**:
     - Current image preview (or placeholder)
     - Buttons: "Gallery", "Camera", "Browse Symbols"
  4. **Audio section**:
     - Record button (🎙) → starts/stops recording
     - Play button (▶) → preview recorded audio
     - Status: "Səs yoxdur" if empty
  5. **Hidden toggle** (switch)
  6. **Action buttons**: Save, Cancel
- Validation:
  - label_az required
  - image optional but recommended
  - audio optional (staff can record later)
- Save behavior:
  - Write image to images/{cardId}.jpg
  - Write audio to audio/{cardId}.m4a
  - Upsert card in DB

### 11.7 BackupRestoreScreen
- Purpose: Export/import full app state
- Layout:
  - **Export section**:
    - "Export Backup" button
    - Description: "Bütün məlumatları ZIP faylına ixrac edin"
  - **Import section**:
    - "Import Backup" button
    - Warning: "Mövcud məlumatlar əvəz olunacaq!"
- Export flow:
  1. Show progress indicator
  2. Create zip with JSON + media
  3. Open share sheet / save to Files
- Import flow:
  1. File picker for .zip
  2. Validate structure
  3. Confirm dialog
  4. Apply atomically
  5. Restart/reload app state

### 11.8 SettingsScreen
- Purpose: Configure app behavior
- Layout:
  - **Grid size**: Radio/segmented control (6 / 12 / 20)
  - **Animations**: Toggle switch
  - **Show labels on cards**: Toggle switch (optional)
- All changes persist to AppSettings immediately

## 12. Error Handling
- missing audio: show “Səs yoxdur”
- invalid media file: show “Fayl tapılmadı”, allow re-record/re-image
- backup import errors: validate zip structure before applying

## 13. Testing & Acceptance Criteria

### Unit Test Coverage
- Repositories: CRUD operations for Category, Card, Settings
- AudioService: play(), playSequence() with valid/invalid URIs
- FileService: saveImage(), saveAudio(), file path resolution
- BackupService: export creates valid zip, import restores state

### Widget Test Coverage
- HomeScreen: renders categories, navigates on tap
- CategoryScreen: sentence bar interactions, card grid rendering
- CardEditorScreen: form validation, save flow

### Integration Test Scenarios

#### Child Mode
| Scenario | Expected |
|----------|----------|
| Tap card with audio | Audio plays, card highlights |
| Tap card without audio | Shows "Səs yoxdur", no crash |
| Build phrase (3 tokens) + Speak | Plays base phrase + 3 audios in sequence |

### Phase 2: Organization Features
- **Organization model**: Schools/centers as accounts
- **License keys**: Unlock features per organization
- **User accounts**: Optional login for therapists
- **Content packs**: Downloadable themed vocabulary sets

### Phase 3: Cloud Sync
- **Cloud backup**: Sync to user's cloud storage
- **Cross-device sync**: Real-time sync for organizations
- **Shared content**: Organization-wide card libraries

### Phase 4: Advanced Features
- **Server-side TTS**: Generate audio with caching
- **Analytics dashboard**: Usage patterns (opt-in)
- **AI recommendations**: Suggest cards based on usage
- **Multiple languages**: Extend beyond Azerbaijani

### Why MVP Architecture Supports Scaling
| MVP Design Choice | Future Benefit |
|-------------------|----------------|
| UUID for all entities | Easy cloud sync, no ID conflicts |
| Deterministic media paths | Simple cloud storage mapping |
| JSON seed/backup format | Content pack distribution |
| Clean layer separation | Add network layer without UI changes |
| Settings table | Feature flags for licensing |

## 16. Success Definition

### MVP Success Metrics
A therapist can:
1. ✅ Install app on Android/iOS tablet (no network required)
2. ✅ Set up a custom board in <10 minutes
3. ✅ Record their own Azerbaijani voice for cards
4. ✅ Child can request needs immediately via tap-to-speak
5. ✅ Export config and import on another device

### What "Perfect MVP" Looks Like
- **Zero crashes** during a therapy session
- **<2 second startup** on mid-range devices
- **100% offline** after initial install
- **Simple enough** that non-technical staff can configure
- **Calm enough** that sensitive children aren't overwhelmedoxdur" |

#### Admin Mode
| Scenario | Expected |
|----------|----------|
| Add card with image + audio | Card appears in category |
| Edit card label | Label updates in grid |
| Hide card | Card disappears from Child Mode |
| Reorder categories | New order persists after restart |
| Export backup | Valid .zip created with JSON + media |
| Import backup on fresh install | Full state restored |

#### Offline Behavior
| Scenario | Expected |
|----------|----------|
| First launch (no network) | Seed data loads, app functional |
| All features without network | 100% functional |
| Airplane mode after use | No degradation |

### Real-World Acceptance Scenario
**"Therapist Setup Test"** (manual QA):
1. Install app on fresh device (no network)
2. Open Admin Mode
3. Create new category "Məktəb" (School)
4. Add 3 cards with gallery images
5. Record Azerbaijani audio for each card
6. Switch to Child Mode
7. Navigate to "Məktəb", tap each card → audio plays
8. Build phrase: "İstəyirəm" + card1 + card2
9. Tap Speak → plays full sequence
10. Export backup to Files
11. Install on second device, import backup
12. Verify all content matches

**Success criteria**: Steps 1-12 complete in <15 minutes, zero crashes

## 14. Repository Structure
- docs/SPEC.md
- data/seed.json
- assets/symbols/
- assets/audio/
- app/ (Flutter code)

## 15. Future Scaling Notes (Not MVP)
- Add backend: Organization + License + FeatureFlags
- Optional cloud sync of vocab packs
- Server-side TTS with caching
- Organization-managed content packs for schools
