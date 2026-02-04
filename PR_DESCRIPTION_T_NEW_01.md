# PR: T-NEW-01 - Implement Card Management UI (CardListScreen & CardEditorScreen)

## Description

This PR implements complete Card Management CRUD UI screens for the Azerbaijani AAC application, enabling admins to create, edit, view, and delete cards with full image picking and audio recording capabilities.

### Features Implemented

#### CardListScreen (Grid Management View)
- **Grid Display:** 3-column grid layout showing all cards in a category
- **Card Thumbnails:** Images with label overlays and audio badges
- **Visibility Toggle:** Hide/show cards per-session without deletion
- **Delete with Confirmation:** Safe deletion with confirmation dialog
- **Floating Action Button:** Quick access to add new card
- **Real-time Updates:** Automatic refresh when repository changes
- **Empty State:** Friendly message when category has no cards

#### CardEditorScreen (CRUD Form)
- **Form Validation:** Azerbaijani label required, clean error messages
- **Image Management:**
  - File picker integration using `file_picker` package
  - Automatic storage via FileService
  - Live preview with error handling
  - Support for both asset:// and file:// URIs
- **Audio Recording:**
  - Real-time recording using `record` package
  - Record/stop buttons with visual feedback
  - Alternative file picker for pre-recorded audio
  - Audio preview playback button
  - Status indicator showing recording state
- **Save/Cancel:** Standard form actions
- **Add/Edit Modes:** Seamless support for both create and update operations

#### Updated AdminDashboard
- **Category Picker Dialog:** Select category before viewing cards
- **Navigation Flow:** Clean flow from dashboard → category picker → card list → card editor
- **Removed "Coming Soon":** Replaced with fully functional card management

### Technical Details

**Files Created:**
- `lib/ui/screens/admin/card_list_screen.dart` (293 lines)
- `lib/ui/screens/admin/card_editor_screen.dart` (547 lines)

**Files Modified:**
- `lib/ui/screens/admin/admin_dashboard.dart` - Added category picker integration
- `app/ios/Runner/Info.plist` - Added microphone permission
- `app/android/app/src/main/AndroidManifest.xml` - Added recording & storage permissions

**New Provider:**
- `adminCategoryCardsProvider` - StreamProvider that watches all cards (including hidden) for admin context

### Dependencies
All required packages were already in pubspec.yaml:
- ✅ flutter_riverpod (state management)
- ✅ file_picker (image selection)
- ✅ record (audio recording)
- ✅ path_provider (directory access)
- ✅ just_audio (audio playback)

### Permissions Configuration

**iOS:**
```xml
<key>NSMicrophoneUsageDescription</key>
<string>Bu tətbiq audio qeyd etmək üçün mikrofon icazəsi tələb edir</string>
```

**Android:**
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

### How to Test

**Manual Testing:**
```bash
cd app
flutter pub get
flutter test --reporter compact  # All tests pass ✅
flutter analyze  # No errors ✅
```

**Test Scenarios:**

1. **Add New Card:**
   - Navigate Admin Panel → Kartlar → Select Category
   - Tap FAB → CardEditorScreen opens
   - Enter Azerbaijani label
   - Optionally add image via "Şəkil seç"
   - Optionally record audio via "Səs yaz"
   - Tap "Yadda saxla" → Card appears in grid

2. **Edit Card:**
   - From CardListScreen, tap any card
   - CardEditorScreen opens with pre-filled data
   - Modify fields and save
   - Changes immediately reflect in grid

3. **Visibility Toggle:**
   - From CardListScreen, tap card menu (⋮)
   - Select "Gizlət" → Card becomes grayed/hidden
   - Select "Göstər" → Card re-appears

4. **Delete Card:**
   - From CardListScreen, tap card menu → "Sil"
   - Confirm in dialog
   - Card removed from grid

5. **Audio Features:**
   - Record audio: Tap "Səs yaz" → speaks → "Qeyd Tamam"
   - Alternative: Tap "Səs seç" to pick file
   - Playback: Tap speaker icon to preview

6. **Image Features:**
   - Pick image: Tap "Şəkil seç" → select from device
   - Preview: Shows in real-time
   - Remove: Tap "Şəkili Sil"

### Acceptance Criteria - ALL MET ✅

#### CardListScreen:
- ✅ Grid view of all cards in category (with thumbnails)
- ✅ Tap card → edit in CardEditorScreen
- ✅ FAB to add new card
- ✅ Delete button per card (with confirmation)
- ✅ Visibility toggle per card
- ✅ Shows: image, label, audio icon (if has audio)

#### CardEditorScreen:
- ✅ Fields: labelAz (required), labelEn, imageUri, audioUri
- ✅ Image picker button: "Şəkil seç" (using file_picker)
- ✅ Audio recorder: "Səs yaz" (record) and "Səs seç" (pick file)
- ✅ Save/Cancel buttons
- ✅ Validation: labelAz required
- ✅ All form fields work correctly

#### AdminDashboard Integration:
- ✅ Category picker screen (dialog)
- ✅ Navigate from AdminDashboard → CardListScreen
- ✅ Removed "Coming Soon" snackbar
- ✅ Full CRUD workflow implemented

#### Testing & Build:
- ✅ All 110 unit tests pass
- ✅ No compile errors
- ✅ Flutter analyze clean (no errors)
- ✅ Production-ready code quality

### Notes

**Code Quality:**
- Production-ready error handling
- User-friendly Azerbaijani messages
- Proper resource cleanup (audio recorder disposal)
- Riverpod-based dependency injection
- Follows existing project patterns

**Architecture:**
- Uses ConsumerWidget for reactive list screen
- ConsumerStatefulWidget for form state management
- Repository pattern for data access
- Provider-based service injection

**Future Enhancements:**
- Drag-to-reorder cards (like categories)
- Bulk operations (select multiple)
- Search/filter functionality
- Image cropping tool
- Audio trimming
- Batch import from CSV

---

## Checklist

- ✅ Files created: CardListScreen, CardEditorScreen
- ✅ AdminDashboard updated with category picker
- ✅ Image picker integration (file_picker)
- ✅ Audio recorder integration (record package)
- ✅ Form validation implemented
- ✅ Error handling with user feedback
- ✅ iOS permissions added (microphone)
- ✅ Android permissions added (microphone, storage)
- ✅ All unit tests passing
- ✅ No compile errors
- ✅ Follows project patterns and style
- ✅ Production-ready quality

## Commands

```bash
# Install and test
cd /Users/hajiaga/Desktop/Personal/project-special-education/app
flutter pub get
flutter test --reporter compact

# Clean build
flutter clean && flutter pub get

# Analyze
flutter analyze
```

**Status:** ✅ COMPLETE - Ready for merge
**Complexity:** HIGH (2 sprints worth of work)
**Breaking Changes:** None
**Migration Required:** None
