<p align="center">
  <img src="https://img.shields.io/badge/SwiftUI-blue?style=for-the-badge&logo=swift&logoColor=white" alt="SwiftUI" />
  <img src="https://img.shields.io/badge/iOS_16+-000000?style=for-the-badge&logo=apple&logoColor=white" alt="iOS 16+" />
  <img src="https://img.shields.io/badge/Swift_6.0+-F05138?style=for-the-badge&logo=swift&logoColor=white" alt="Swift 6.0+" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="MIT License" />
</p>

<h1 align="center">
  ✨ PrettyUI Demo
</h1>

<p align="center">
  <strong>A beautiful wallet app showcasing the full power of <a href="https://github.com/ajagatobby/PrettyUI">PrettyUI</a></strong>
</p>

<p align="center">
  Experience 20+ ready-to-use SwiftUI components in action — from elegant cards and buttons<br/>to smooth animations, modals, toasts, and a complete design system.
</p>

---

## 🎯 What's Inside

This demo app simulates a modern **crypto wallet experience**, demonstrating how PrettyUI components work together to create polished, production-ready interfaces.

### 📱 App Screens

|                        Home                         |                       Activity                        |                Settings                 |
| :-------------------------------------------------: | :---------------------------------------------------: | :-------------------------------------: |
| Dashboard with balance, quick actions, wallet cards | Transaction history with filtering & skeleton loading | Profile, theming, preferences & sidebar |

---

## 🧩 Components Showcased

The demo puts nearly every PrettyUI component through its paces:

### Core Components

| Component       | Demo Location          | Features Shown                                                  |
| --------------- | ---------------------- | --------------------------------------------------------------- |
| **PButton**     | Quick Actions, Modals  | Primary, Secondary, Destructive variants; icons; loading states |
| **PIconButton** | Header, Actions        | Outline, Ghost variants; tooltips; popovers                     |
| **PCard**       | Wallet Cards, Activity | Elevated, Flat, Standard variants; press states; selection      |
| **PTextField**  | Send Money Modal       | Floating labels; leading icons; validation errors               |
| **PText**       | Throughout             | All typography styles from headline to caption                  |

### Navigation

| Component      | Demo Location    | Features Shown                    |
| -------------- | ---------------- | --------------------------------- |
| **PBottomTab** | Main Tab Bar     | Tab triggers, panes, transitions  |
| **PTopTab**    | Activity Filters | Pills style, segmented selection  |
| **PSidebar**   | Settings Menu    | Full-height sidebar with sections |

### Feedback & Overlays

| Component       | Demo Location       | Features Shown                   |
| --------------- | ------------------- | -------------------------------- |
| **PModal**      | Send/Receive Money  | Top, Bottom, Center positions    |
| **PModalAlert** | Logout Confirmation | Destructive variant with actions |
| **PToast**      | Throughout          | Success, Info, Warning variants  |
| **PPopover**    | Notification Menu   | Menu items, dividers, actions    |
| **PTooltip**    | Avatar Hover        | Contextual information display   |
| **PAlert**      | Activity View       | Warning and Error inline alerts  |

### Loading States

| Component     | Demo Location    | Features Shown              |
| ------------- | ---------------- | --------------------------- |
| **PSpinner**  | Activity Loading | Orbit style with label      |
| **PSkeleton** | Activity Loading | Rectangle and Circle shapes |

### Data Display

| Component      | Demo Location   | Features Shown                                 |
| -------------- | --------------- | ---------------------------------------------- |
| **PAvatar**    | Header, Profile | Image URLs, Initials, Status indicators        |
| **PList**      | Settings        | Inset grouped style, toggle items, accessories |
| **PAccordion** | FAQ Screen      | Expandable sections                            |

---

## 🎨 Theme Support

The demo includes a built-in **Theme Picker** showcasing all four PrettyUI themes:

```swift
.prettyTheme(.sky)      // 🌊 Vibrant cyan-blue (default)
.prettyTheme(.indigo)   // 💜 Purple/indigo accent
.prettyTheme(.emerald)  // 🌿 Teal/green accent
.prettyTheme(.amber)    // 🌅 Orange/amber accent
```

Switch themes in real-time from **Settings → Theme** to see how all components automatically adapt their colors, shadows, and styling.

---

## 🏗️ Architecture

```
PrettyUI Demo/
├── PrettyUI_DemoApp.swift       # App entry point with theme setup
├── Config/
│   └── PrettyUITheme.swift      # Theme configuration
├── Models/
│   └── MockData.swift           # Sample wallets, transactions, FAQ
└── Views/
    ├── MainTabView.swift        # Bottom tab navigation
    ├── Home/
    │   ├── HomeView.swift       # Dashboard with balance & wallets
    │   └── Components/
    │       ├── BalanceCard.swift
    │       ├── QuickActionsMenu.swift
    │       └── WalletCard.swift
    ├── Activity/
    │   ├── ActivityView.swift   # Transaction history
    │   └── Components/
    │       ├── TransactionRow.swift
    │       └── TransactionDetailModal.swift
    └── Settings/
        ├── SettingsView.swift   # Profile & preferences
        ├── FAQView.swift        # FAQ with accordion
        ├── ProfileEditView.swift
        └── Components/
            └── ThemePicker.swift
```

---

## 🚀 Getting Started

### Prerequisites

| Requirement | Version |
| ----------- | ------- |
| Xcode       | 16.0+   |
| iOS         | 16.0+   |
| Swift       | 6.0+    |

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/ajagatobby/PrettyUI.git
   cd PrettyUI-Org/PrettyUI\ Demo
   ```

2. **Open in Xcode**

   ```bash
   open "PrettyUI Demo.xcodeproj"
   ```

3. **Run the app**
   - Select your target device or simulator
   - Press `⌘R` to build and run

> **Note:** The PrettyUI package is linked via Swift Package Manager and will resolve automatically.

---

## 💡 Code Examples

### Setting Up the Theme

```swift
import SwiftUI
import PrettyUI

@main
struct PrettyUI_DemoApp: App {
    @StateObject private var toastManager = PToastManager()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(toastManager)
                .prettyTheme(.sky)
                .pPopoverRoot()
                .pToastContainer(manager: toastManager)
        }
    }
}
```

### Creating a Wallet Card

```swift
PCard {
    HStack(spacing: 14) {
        Image(systemName: wallet.icon)
            .foregroundStyle(wallet.color)

        VStack(alignment: .leading) {
            PText(wallet.name)
                .style(.bodyLarge)
            PText(wallet.shortAddress)
                .style(.caption)
                .foregroundStyle(colors.mutedForeground)
        }

        Spacer()

        PText("$\(wallet.formattedBalance)")
            .style(.headline)
    }
}
.pressable { onTap() }
.selected(isSelected)
.variant(.elevated)
```

### Showing a Toast

```swift
@EnvironmentObject var toastManager: PToastManager

// Success toast
toastManager.show("Transaction sent!", variant: .success)

// Error toast
toastManager.show("Network error", variant: .error)

// Info toast with custom duration
toastManager.show("Copied to clipboard", variant: .info)
```

### Modal Presentation

```swift
@State private var showModal = false

var body: some View {
    PButton("Send Money") {
        showModal = true
    }
    .pModal(isPresented: $showModal, position: .bottom) {
        PModalContent("Send Money")
            .icon("arrow.up.right.circle")
            .description("Send funds to another wallet")
            .actions {
                // Your form content
            }
    }
}
```

---

## 📸 Screenshots

<p align="center">
  <i>Coming soon — beautiful screenshots of the app in action!</i>
</p>

---

## 🔗 Related Links

- **PrettyUI Package**: [github.com/ajagatobby/PrettyUI](https://github.com/ajagatobby/PrettyUI)
- **Documentation**: See the main PrettyUI README for full component documentation
- **Issues**: [Report bugs or request features](https://github.com/ajagatobby/PrettyUI/issues)

---

## 📄 License

This demo app is released under the **MIT License**. See [LICENSE](../LICENSE) for details.

---

<p align="center">
  Built with ❤️ by <strong>Ajaga Abdulbasit</strong>
</p>

<p align="center">
  <a href="https://github.com/ajagatobby/PrettyUI">⭐ Star PrettyUI on GitHub</a>
</p>
