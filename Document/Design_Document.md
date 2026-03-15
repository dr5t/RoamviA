# RoamviA - Design Document

## 1. Design Language & Brand Identity
- **Name**: RoamviA
- **Logo**: Golden Crown & Shield detailing a sunset flight over an ocean (file: `assets/images/app_logo.png`).
- **Typography**: Google Fonts — 'Playfair Display' for Headings & Accents; 'Inter' or system defaults for core legibility.
- **Color Palette**: 
  - *Primary*: Deep Teal / Marine Green
  - *Accent*: Sunset Gold / Accent Amber / Accent Purple
  - *Surfaces*: Pure White & Glassmorphism Blur Effects
  - *Text*: `#222222` (Primary Dark), `#666666` (Muted/Secondary)
  
## 2. Core Screens & Architecture

### 2.1 Navigation Structure
**Top App Bar**: Unified header containing the Logo and Profile snippet.
**Bottom Navigation Bar (Mobile)**: Icons for Dashboard (Saved Trips), Journeys, Create Trip, and Account.
**Global Floating Action Button**: A persistent, semi-transparent Red SOS Button visible strictly on the Dashboard and active itinerary views.

### 2.2 Dashboard Page (`dashboard_page.dart`)
- **Header**: Welcomes the user with profile context and dynamically updating UI state (e.g. `_uiRefreshTimer`).
- **Safety Timer Card**: Central focal point. A rounded container with 15/30/60 minute quick-select options, converting into a large numerical countdown when active.
- **Travel Guardian Toggle Card**: Sub-surface featuring the "Shield" icon and a sleek toggle switch to enable background anomaly detection. Emits a pulsing "Status: Active Tracking" badge.
- **Trip Grids**: Horizontal scrolls presenting Destination Wishlists and Upcoming Journeys.

### 2.3 Emergency Flow (`emergency_page.dart`)
A high-stress, focused UX.
- **Phase 1 (Standby/Countdown)**: Deep red alert-driven background. Screen centers a massive 3-second countdown ring.
- **Interruption**: A horizontal "Swipe to Cancel" slider to halt operations.
- **Phase 2 (Active Dispatch)**: Transition cleanly into map-based context.
  - *Upper fold*: Large flashing "SOS DISPATCHED" text alongside parsed metadata (Battery, Trip Name, Timestamp, GPS Coordinates).
  - *Mid fold*: A live map interface simulating movement or a static pin of the user's location.
  - *Lower fold*: Three immense, accessible buttons targeting rapid OS telephone launches: Police, Ambulance, Contact Support.

## 3. UI/UX Patterns
- **Glassmorphism**: Employed heavily across cards (`Glassmorphism.blurCard`) to yield a premium, modern, iOS-like depth effect over complex background images.
- **Haptic Feedback**: Leveraging the `vibration` package to confirm hardware events like "SOS Triggered" or "Swipe to Cancel" completion.
- **Mock Overlays**: Temporary UI snippets that print to console instead of launching APIs (Offline SMS simulators).
