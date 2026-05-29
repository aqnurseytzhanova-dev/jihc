# Study Partner App

**Author:** Aqnur Seytzhanova  
**Student ID:** 090321654053  
**Accent color:** Blue `#0B7EF3`

Study Partner App is a Flutter + Firebase mobile application for college students to find study partners, create study groups, track completed sessions, and communicate in realtime.

## Screenshot

![Study Partner App logo](assets/images/jihc.png)

## Tech Stack

- Flutter
- Provider state management
- Firebase Authentication
- Google Sign-In
- Email/password registration and login
- Cloud Firestore
- Firebase Storage
- Image Picker for camera/gallery uploads

## Feature List

- Google Sign-In
- Email/password registration and login
- Forgot password
- Logout returns to the login screen
- Authenticated user's UID is used as the Firestore `/users/{uid}` document key
- Realtime Firestore study group feed
- Create, read, update, and delete study groups
- Join and leave groups
- View group members
- Upload group cover images from camera or gallery
- Uploaded group images are displayed in group cards/details
- Edit profile
- Upload profile photo from camera or gallery
- View joined groups
- Progress tracker with completed study sessions
- Visual weekly progress bar
- Realtime group chat
- Notifications page
- Settings page
- Loading, empty, and error states
- Working bottom navigation bar
- Consistent blue/white theme

## Firestore Data Structure

### `users`

Document path: `/users/{uid}`

The authenticated user's Firebase UID is used as the document ID.

Fields:

- `uid`
- `fullName`
- `email`
- `department`
- `profileImage`
- `bio`

Subcollection:

- `/users/{uid}/progress`

Progress fields:

- `title`
- `subject`
- `minutes`
- `completedAt`

### `study_groups`

Document path: `/study_groups/{groupId}`

This is the main CRUD entity.

Fields:

- `groupId`
- `title`
- `subject`
- `description`
- `createdBy`
- `members`
- `createdAt`
- `coverImage`

Subcollection:

- `/study_groups/{groupId}/messages`

Message fields:

- `senderId`
- `senderName`
- `text`
- `createdAt`

## CRUD Checklist

Main entity: `study_groups`

- Create: `CreateGroupScreen`
- Read: `HomeScreen`, `GroupDetailScreen`, `GroupSearchScreen`
- Update: `EditGroupScreen`
- Delete: creator-only delete button in `GroupDetailScreen`

## Screen Count

The app contains 25+ screens/views:

1. Auth gate
2. Onboarding slide 1
3. Onboarding slide 2
4. Onboarding slide 3
5. Login
6. Register
7. Forgot password
8. Main shell
9. Home
10. Group search
11. Recommended groups
12. Create group
13. Group details
14. Edit group
15. Group members
16. Group discover
17. Chat list
18. Chat
19. Profile
20. Edit profile
21. Joined groups
22. Progress
23. Add progress
24. Progress history
25. Progress stats
26. Notifications
27. Settings
28. Help
29. Privacy
30. About

## Firebase Security

Rules are included in:

- `firestore.rules`
- `storage.rules`

Security behavior:

- Users can create/update/delete only their own `/users/{uid}` document.
- Users can create/update/delete only their own `/users/{uid}/progress` documents.
- Study group content can be updated/deleted by the group creator.
- Group members can read/send chat messages only after joining the group.
- Storage uploads are restricted to authenticated users and image files.

Deploy rules:

```bash
firebase deploy --only firestore:rules,storage
```

## Firebase Setup

1. Create a Firebase project.
2. Enable Authentication providers:
   - Email/Password
   - Google
3. Enable Cloud Firestore.
4. Enable Firebase Storage.
5. Add Android app package `com.example.jihc`.
6. Place `google-services.json` in `android/app/`.
7. For web Google login, add your local origin such as `http://localhost:64046` in Google Cloud OAuth authorized JavaScript origins if Google shows `origin_mismatch`.

## Run

```bash
flutter pub get
flutter run
```

## Build APK

```bash
flutter build apk --debug
```

The APK output is created at:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Upload the compiled APK to the GitHub Releases section before submission.
