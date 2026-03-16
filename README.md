# Tic-Tac-Toe (iOS Multiplayer Game)

A modern, fast-paced Tic-Tac-Toe game built natively for iOS using **SwiftUI**. 
This app allows users to play a classic game locally on a single device or challenge friends over a local Wi-Fi/Bluetooth network without needing an external server.

## 📸 Screenshots

<p align="center">
  <img src="https://github.com/user-attachments/assets/0f956b92-f9b9-4110-ab4f-2f0fa64d838b" width="250" />
  <img src="https://github.com/user-attachments/assets/e3c2186c-59e1-4bab-807f-bef815e4d3f3" width="250" />
  <img src="https://github.com/user-attachments/assets/3bb0e124-e63f-4f77-9014-858e5950cacc" width="250" />
</p>

<p align="center">
  <img src="https://github.com/user-attachments/assets/23b8745f-ca3b-48b3-a107-9ac36c992097" width="250" />
  <img src="https://github.com/user-attachments/assets/719bd066-3705-4043-84ce-1cb337fb0fa5" width="250" />
  <img src="https://github.com/user-attachments/assets/533a7015-3702-4c4b-80cc-bbd1cc8914c8" width="250" />
</p>


## ✨ Features

*  **Two Game Modes:** Play locally on one screen or over the local network.
*  **Peer-to-Peer Networking:** Seamlessly discover and invite nearby players using Apple's `MultipeerConnectivity` framework.
*  **Move Timer:** A 15-second timer per turn keeps the gameplay dynamic and fast.
*  **Background Audio:** Features continuous background music powered by `AVFoundation`.
*  **Smart Rematch System:** Send, wait for, and accept rematch requests without leaving the game screen.
*  **Surrender & Leave:** Gracefully forfeit the match with real-time alerts sent to the opponent.

## 🛠️ Technologies & Frameworks

* **Language:** Swift
* **UI Framework:** SwiftUI
* **Networking:** MultipeerConnectivity (Bonjour services, TCP/UDP)
* **Media:** AVFoundation

## 🚀 How to Run

1. Clone this repository to your Mac.
2. Open the project in **Xcode**.
3. Select your physical iOS device (Network features do not work reliably on the Simulator).
4. Build and Run (`Cmd + R`).

## 👨‍💻 Author
Created by Oskar Swat as a learning project to explore SwiftUI and local networking on iOS.
