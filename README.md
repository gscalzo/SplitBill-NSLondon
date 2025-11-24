# 🧾 Bill Splitter

**Effortlessly split bills with friends using AI.**

Bill Splitter is a modern iOS application designed to take the pain out of sharing expenses. Whether it's a group dinner, a night out, or a shared household expense, Bill Splitter uses advanced AI to scan receipts and lets you assign items to people with a simple tap.

---

## ✨ Features

*   **📸 Smart Scanning**: Snap a photo of any receipt. Our AI-powered OCR (powered by OpenAI) automatically detects items, prices, and quantities.
*   **🤖 AI Intelligence**: Handles complex UK receipt formats, service charges, and messy layouts with ease.
*   **👥 Flexible Assignment**: Assign items to one person, split them equally among a group, or share specific items.
*   **🎨 Custom Experience**: A sleek, dark-mode interface with a custom camera overlay for a premium feel.
*   **📊 Instant Breakdown**: See exactly who owes what in real-time.

---

## 🚀 How It Works

### 1. Welcome & Events
Start with a sleek splash screen and manage all your bill splitting events from the main dashboard.
<p align="center">
  <img src="docs/images/splash.png" width="40%" />
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/events.png" width="40%" />
</p>

### 2. Assign Items
The AI parses the receipt into a clean list. Simply tap items to assign them to your friends. Colored indicators show who is paying for what.
<p align="center">
  <img src="docs/images/items.png" width="40%" />
</p>

### 3. Settle Up
View a clear breakdown of the total costs per person, including their share of any service charges.
<p align="center">
  <img src="docs/images/breakdown.png" width="40%" />
</p>

---

## 🛠 Under the Hood

Bill Splitter is built with cutting-edge iOS technologies:

*   **SwiftUI**: 100% SwiftUI for a declarative, reactive user interface.
*   **MVVM Architecture**: Clean separation of logic and views for testability and maintainability.
*   **OpenAI API**: Leverages GPT-4o for robust image analysis and receipt parsing, far surpassing traditional OCR SDKs.
*   **SwiftData**: Modern persistence framework for saving events and history.
*   **UIKit Integration**: Seamlessly integrates `UIImagePickerController` with a custom overlay for a branded camera experience.

---

## 📦 Requirements

*   iOS 17.0+
*   OpenAI API Key (configured in `OpenAIOCRService.swift`)
*   Camera access

---

*Built with ❤️ by Giordano Scalzo*
