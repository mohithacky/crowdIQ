# CrowdIQ: Smart Venue Experience System (SVES)

CrowdIQ is a professional, full-stack stadium management and crowd simulation platform designed for large-scale sporting and entertainment events. It bridges the gap between event organizers (Admins) and attendees (Audience) to ensure safe, efficient, and high-quality venue experiences.

---

## 🎯 Chosen Vertical: Smart Venue & Stadium Management

CrowdIQ focuses on the **Stadium/Sports Arena** vertical. Modern stadiums face critical challenges in crowd control, vendor management, and real-time navigation. Our solution provides a digital twin of the venue to monitor operations and guide fans simultaneously.

---

## 🧠 Approach and Logic

### 1. Dual-Role Architecture
The system is logically split into two distinct environments powered by a unified Firebase backend:
*   **Audience Simulation:** A "Hybrid Sandbox" where fans can navigate a live stadium map, check wait times at gates/stalls, and receive real-time updates.
*   **Admin Panel:** A comprehensive dashboard for organizers to configure the venue, manage assets (Staff, Vendors, Gates), and monitor live crowd density via data visualizations.

### 2. High-Fidelity Simulation
The core logic utilizes a particle-based swarm physics engine (simulated in Flutter) to model crowd movement. 
*   **Logic:** Agents use "Target Seeking" and "Collision Avoidance" algorithms to navigate toward specific zones (Gates, Food Stalls). 
*   **Real-time Metrics:** Wait times are calculated based on agent density within specific "Trigger Zones" on the map.

### 3. Serverless Integration
By integrating **Firebase Authentication** and **Google Cloud Run**, the system ensures:
*   Secure access control for administrative functions.
*   Persistent storage for stadium configurations (so data isn't lost on refresh).
*   Global scalability for the web-based dashboard.

---

## 🛠️ How the Solution Works

1.  **Authentication:** Users log in via the `LoginScreen`. Admin credentials are verified against Firebase Auth.
2.  **Configuration:** Admins add/edit venue assets (e.g., "North Gate", "Nacho Stand") in the management tabs. This data is synced to the simulation.
3.  **Real-time Monitoring:** The `Admin Dashboard` displays live statistics (Active Staff, Occupied Gates, Alert Levels) derived from the simulation state.
4.  **Navigation:** On the audience side, users see a "You Are Here" agent on the map and can select targets (Gates/Vendors). The UI provides estimated wait times based on simulated congestion.

---

## 📝 Assumptions Made

*   **Network Stability:** The system assumes a persistent internet connection for real-time Firebase syncing between the Admin Dashboard and the Audience devices.
*   **Device Performance:** The crowd simulation (up to 300+ agents) assumes modern mobile or web browsers capable of hardware-accelerated canvas rendering.
*   **User Roles:** It is assumed that only authorized event staff have access to the Admin email (`admin@crowdiq.com`), while the general public uses the "Audience" mode without an account.
*   **Scale:** The map coordinate system is normalized for a standard stadium layout, with physics units mapped to a pixel-based coordinate space for visualization.

---

## 🚀 Technical Stack

*   **Frontend:** Flutter (Web & Mobile)
*   **Backend:** Firebase (Auth, Firestore)
*   **Deployment:** Docker, Nginx, Google Cloud Run
*   **Logic:** Custom Dart-based Swarm Physics Engine
