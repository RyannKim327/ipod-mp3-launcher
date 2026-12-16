# RetroPod Launcher — Project Agenda

## 1. Project Overview

**Project Name:** RetroPod Launcher

**Concept:** A retro-inspired launcher based on the classic Apple iPod interface, featuring the nostalgic click-wheel navigation system, Nokia 3310-inspired visual aesthetics, and modern customization options.

The goal is to create a minimalist digital environment that makes accessing music, ebooks, browsers, and applications feel like using a classic portable music player.

The launcher should prioritize simplicity, nostalgia, personalization, and reduced social media distractions.

---

## 2. Main Menu

The main menu will contain four primary sections:

### 2.1 Music

A music player inspired by the original Apple iPod music interface.

**Features:**

- Album artwork display.
- Music library.
- Playlists.
- Songs.
- Artists.
- Albums.
- Genres.
- Audiobooks.
- Now Playing.
- Playback controls.
- Shuffle and repeat.
- Recently Played.
- Search music library.

**Now Playing Interface:**

- Album artwork.
- Song title.
- Artist name.
- Album name.
- Playback progress.
- Previous and next track.
- Play and pause.
- Volume control.

The music interface should retain the nostalgic iPod experience while supporting modern music playback capabilities.

### 2.2 Ebook

A built-in ebook reader designed to encourage reading and reduce unnecessary social media usage.

**Features:**

- Personal ebook library.
- Recently opened books.
- Reading progress.
- Bookmarks.
- Reading history.
- Search books.
- Import ebooks from local storage.
- Download ebooks from supported sources.
- Book categories and collections.

**Supported Formats:**

- EPUB
- PDF
- TXT

**Reading Interface:**

- Minimalist reading screen.
- Adjustable font size.
- Light and dark reading modes.
- Customizable background color.
- Bookmark functionality.
- Page navigation.

**Download Sources:**

Allow users to discover and download ebooks from supported sources, prioritizing legitimate free ebook repositories and public-domain collections.

### 2.3 Browser

A built-in browser accessible directly from the main menu.

**Features:**

- Default browser interface.
- Search engine integration.
- URL navigation.
- Bookmarks.
- Browsing history.
- Tabs.
- Basic browsing controls.

The browser should remain lightweight and visually consistent with the launcher.

### 2.4 All Apps

A dedicated menu for accessing installed applications.

**Features:**

- Display installed applications.
- Application icons and names.
- Search applications.
- Launch applications.
- Alphabetical sorting.
- Recently used applications.
- Favorites.

The application list should follow the same retro-inspired interface as the main launcher.

---

## 3. Navigation System

### 3.1 Classic iPod Navigation

Implement a navigation experience inspired by the original iPod click wheel.

The interface should support:

- Circular scrolling.
- Up and down navigation.
- Left and right navigation where applicable.
- Center selection button.
- Back navigation.
- Clickable navigation controls.

### 3.2 Scroll Wheel Interaction

The circular navigation wheel should support both touch and mouse interactions where available.

**Interaction behavior:**

- Rotate or swipe around the wheel to navigate menu options.
- Click the center button to select an item.
- Use the outer wheel for scrolling.
- Provide visual feedback when selecting options.
- Support smooth scrolling and responsive interactions.

### 3.3 Custom Navigation

Users should be able to customize how they navigate the launcher.

Possible navigation options:

- Classic circular scroll.
- Touch-based scrolling.
- Button-based navigation.
- Keyboard navigation.
- Click-to-select navigation.

The navigation system should remain functional and intuitive across different screen sizes.

---

## 4. Customization System

### 4.1 Color Customization

Provide a built-in color picker that allows users to customize the launcher's appearance.

**Customizable elements:**

- Main interface color.
- Navigation wheel color.
- Selection highlight.
- Background color.
- Accent color.
- Text color.

### 4.2 Automatic Text Contrast

The launcher should automatically adjust text colors based on the selected background.

**Rules:**

- Light background = Black text.
- Dark background = White text.

Use automatic contrast detection to maintain readability.

Users may also have the option to manually override text colors.

### 4.3 Wallpaper Customization

Users should be able to replace the default retro wallpaper with their own images.

**Features:**

- Default Nokia 3310-inspired wallpaper.
- Upload custom wallpaper.
- Choose an image from device storage.
- Adjust wallpaper positioning.
- Wallpaper scaling.
- Wallpaper opacity adjustment.

**Wallpaper Visibility:**

The wallpaper should appear behind the launcher interface rather than replacing the entire interface.

Apply a translucent screen layer or overlay to ensure menu text, icons, and navigation elements remain readable.

Allow users to adjust the overlay opacity.

---

## 5. Visual Design

### 5.1 Default Theme

The default appearance should combine:

- Classic Apple iPod interface.
- Nokia 3310-inspired retro aesthetics.
- Pixel-inspired wallpaper elements.
- Minimalist interface components.
- Nostalgic monochrome color schemes.

### 5.2 Interface Style

The interface should feel like an old portable digital device.

Design references:

- Classic iPod menu.
- Nokia 3310 screen aesthetics.
- Retro LCD display.
- Pixel-style typography.
- Rounded or pixel-inspired interface elements.

### 5.3 Main Screen Layout

The main screen should display:

1. Device header or status information.
2. Main menu options.
3. Current selection indicator.
4. Navigation wheel.
5. Optional date and time.

The four primary menu items should be immediately accessible.

---

## 6. Settings Menu

Create a dedicated Settings section accessible through the launcher.

**Settings categories:**

- Appearance
- Theme customization
- Color picker
- Wallpaper settings
- Wallpaper opacity
- Navigation settings
- Scroll wheel settings
- Music settings
- Ebook settings
- Browser settings
- Application settings
- About

All user customizations should persist after closing or restarting the launcher.

---

## 7. User Experience Goals

The launcher should focus on the following principles:

1. **Minimalism:** Keep the interface clean and easy to navigate.
2. **Nostalgia:** Preserve the recognizable iPod experience.
3. **Customization:** Let users personalize their device.
4. **Accessibility:** Support multiple navigation methods.
5. **Distraction Reduction:** Encourage music listening and ebook reading instead of endless social media browsing.
6. **Consistency:** All sections should follow the same retro visual language.

---

## 8. Suggested Development Phases

### Phase 1 — Core Launcher

- Main menu.
- Retro interface.
- Basic navigation.
- Circular scroll wheel.
- Menu selection.

### Phase 2 — Music Player

- Music library.
- Album artwork.
- Playlists.
- Playback controls.
- Now Playing interface.

### Phase 3 — Ebook Reader

- Ebook library.
- EPUB, PDF, and TXT support.
- Reading interface.
- Bookmarks.
- Ebook importing and downloads.

### Phase 4 — Browser and Applications

- Built-in browser.
- All Apps menu.
- Application launching.

### Phase 5 — Customization

- Color picker.
- Wallpaper upload.
- Wallpaper opacity.
- Automatic text contrast.
- Navigation customization.

### Phase 6 — Polish and Optimization

- Animations.
- Smooth transitions.
- Responsive layout.
- Persistent settings.
- Performance optimization.
- Accessibility improvements.

---

## 9. Overall Vision

RetroPod Launcher should feel like carrying a modern version of a classic iPod.

It should not simply look retro; its interactions should also recreate the simplicity and satisfaction of navigating an old portable music player.

The final experience should combine the nostalgic charm of the iPod, the visual personality of the Nokia 3310, and the flexibility of a modern launcher.

**Design Philosophy: Less scrolling through social media, more listening, reading, and enjoying your device.**

## 10. Permissions Management

The launcher should request and manage the necessary device permissions to support its features.

### 10.1 File Access Permissions

Required for accessing local music, ebooks, and custom wallpapers.

**Features:**

- Access music files stored on the device.
- Import ebooks (EPUB, PDF, TXT).
- Select custom wallpaper from device storage.
- Browse supported local files.
- Allow users to select specific files or folders.
- Handle permission denial gracefully.

**Permission behavior:**

- Request file access only when the user accesses a feature that needs it.
- Prefer Android's Storage Access Framework and system file picker where possible.
- Avoid requesting unrestricted storage access unless absolutely necessary.

### 10.2 Notification Permissions

Required for music playback notifications and playback controls.

**Features:**

- Display current song information.
- Show album artwork where supported.
- Provide play/pause controls.
- Previous and next track controls.
- Display playback progress where supported.
- Allow users to control notification visibility.

**Permission behavior:**

- Request notification permission when needed.
- Explain why notifications are required.
- Continue allowing music playback if notification permission is denied, subject to Android background execution restrictions.

### 10.3 Permission Settings

Add a dedicated Permissions section under Settings.

Display:

- File access status.
- Notification permission status.
- Permission descriptions.
- Enable or manage permission shortcuts.
- Instructions for changing permissions through Android Settings.

**Important:** Never assume a permission has been granted. Check the current permission state before accessing protected resources.

### 10.4 Permission Design Principles

- Request permissions only when necessary.
- Explain the purpose of each permission.
- Respect user privacy.
- Handle denied and revoked permissions.
- Never access files without user authorization.
- Keep the launcher functional when optional permissions are unavailable.
