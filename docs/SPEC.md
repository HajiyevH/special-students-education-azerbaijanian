# Autism AAC Education App (Azerbaijani) — MVP Specification

## 1. Purpose
Build an offline-first AAC-style mobile app for Azerbaijani-speaking autistic children used in schools/therapy centers:
- tap picture/symbol -> play Azerbaijani audio
- build simple phrases -> speak phrase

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
2) Category board (grid of cards)
3) Tap card -> plays Azerbaijani audio
4) Sentence bar:
   - base phrase token #1: “İstəyirəm …” (I want …)
   - base phrase token #2: “Mənə kömək et” (Help me)  [picked as high-frequency, cross-language useful]
   - tapping cards appends tokens to bar
   - Speak button plays audio sequence
   - Clear + Backspace supported
5) Admin Mode (no PIN):
   - Add/edit card: label_az, image, audio recording
   - Hide/unhide cards
   - Reorder categories and cards (simple up/down or drag)
6) Backup/Restore:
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
- Default grid size: 12 cards per board (configurable: 6/12/20)
- Card tap feedback: highlight + immediate audio
- Do NOT randomize card positions
- Calm UI: minimal animations, no background music
- Always-visible sentence bar on category screen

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
- category_id: string (uuid)
- label_az: string
- image_uri: string  // local file path OR bundled asset key
- audio_uri: string  // local file path OR bundled asset key (or empty if not set)
- is_hidden: bool
- sort_order: int
- created_at: string (iso)
- updated_at: string (iso)

### AppSettings
- grid_size: int  // 6, 12, 20
- animations_enabled: bool
- language_mode: string ("az")
- base_phrase_1_text: string ("İstəyirəm")
- base_phrase_1_audio_uri: string (bundled)
- base_phrase_2_text: string ("Mənə kömək et")
- base_phrase_2_audio_uri: string (bundled)

### Runtime-only State (not persisted)
#### PhraseToken
- type: "base" | "card"
- display_text: string
- audio_uri: string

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
- Tapping cards appends PhraseTokens
- Sentence bar shows base phrase + selected tokens

### Phrase speak
- Build list of audio URIs:
  - base phrase audio (one of two, selected by user)
  - each selected card audio
- AudioService.playSequence(uris) plays sequentially (playlist)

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
### 11.1 HomeScreen (Categories)
- category tiles
- admin button

### 11.2 CategoryScreen (Board)
- sticky sentence bar:
  - base phrase selector (İstəyirəm / Mənə kömək et)
  - tokens list
  - Speak, Clear, Backspace
- card grid
- back navigation

### 11.3 AdminDashboard
- list categories
- manage cards
- backup/restore
- settings (grid size, animations)

### 11.4 CardEditor
- label_az text field
- image picker (gallery/camera) and symbol picker (optional)
- audio recorder + playback
- is_hidden toggle
- save

## 12. Error Handling
- missing audio: show “Səs yoxdur”
- invalid media file: show “Fayl tapılmadı”, allow re-record/re-image
- backup import errors: validate zip structure before applying

## 13. Testing & Acceptance Criteria
Child Mode:
- tapping card plays correct audio
- phrase speak plays base phrase + tokens in order
- hidden cards not shown

Admin Mode:
- add/edit works
- backup export/import restores complete state on a clean install

Offline:
- all features work without internet after install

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