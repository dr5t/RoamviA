# RoamviA - Product Requirements Document (PRD)

## 1. Product Overview
RoamviA is a comprehensive, intelligent travel companion application designed to ensure traveler safety, streamline itinerary planning, and foster a community of explorers. It leverages real-time tracking, an AI-powered travel assistant, and an intuitive UI to provide peace of mind and convenience for tourists navigating unfamiliar territories.

## 2. Target Audience
- Solo Travelers seeking enhanced personal security.
- Group Tourists coordinating complex itineraries.
- Adventurers exploring off-the-grid destinations requiring offline functionality.

## 3. Core Features

### 3.1 Emergency SOS System (Priority: High)
- **Instant Activation**: 3-second long-press on a dedicated floating dashboard button.
- **Hardware Trigger**: Listeners for 3 rapid physical device shakes.
- **Data Dispatch**: Automatically aggregates GPS coordinates, battery status, timestamp, device identifier, and trip details.
- **Offline Fallback**: Submits payloads via local SMS gateways when HTTP sockets fail.
- **Fake Alert Prevention**: Swipe-to-cancel sliders with immediate visual feedback.

### 3.2 Proactive Protection & Guardian Mode (Priority: High)
- **Safety Timer**: Countdown timer (15, 30, 60 minutes) that auto-triggers the SOS payload if not dismissed by the user.
- **Travel Guardian Mode**: Background continuous tracking logic.
  - *Route Deviation*: Identifies sudden anomalies in coordinate paths.
  - *Unexpected Stop Detection*: Monitors for prolonged periods of static GPS data while traversing a route.
- **Refuge Routing**: Displays the nearest Police Stations, Hospitals, and Hotels during an active SOS state.

### 3.3 Itinerary & Trip Planning (Priority: Medium)
- **Dynamic Dashboard**: Centralized view for Upcoming Journeys, Saved Trips, and Itinerary generation.
- **AI Integration**: AI-suggested POIs and intelligent packing lists based on destination tracking.

## 4. Technical Constraints & Security
- Strict compliance with Location Permissions (Foreground & Background).
- Must function minimally without an active data connection.
- Payload transit must be secure.
