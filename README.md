# 📱 On-Device AI LLM App (Flutter)

Run **small open-source LLMs fully on-device** — no cloud, no API keys, no data leakage.  
This project enables users to **download, manage, and run lightweight LLMs** (e.g. Gemma-class models) directly on their phone using **Flutter** and the **Cactus runtime**.

---

## ✨ Features

- 🔒 **100% On-Device Inference** — works offline, privacy-first
- 📥 **Model Downloader** — fetch and manage small LLMs on demand
- ⚡ **Optimized Runtime** — mobile-friendly inference via Cactus
- 📱 **Cross-Platform** — Android & iOS (Flutter)
- 🧠 **Local AI Chat / Tasks** — no servers, no tracking

---

## 🧩 Architecture Overview

```text
Flutter App
   ↓
Cactus Runtime (native bindings)
   ↓
On-device LLM execution (CPU / mobile-optimized)
````

> **Note**
> Cactus abstracts the low-level inference engine. Internally it may leverage technologies such as `llama.cpp`, but this project **depends only on Cactus’s public APIs**.

---

## 🤖 Supported Models

Designed for **small, mobile-friendly LLMs**, including:

* Gemma-class models
* Quantized GGUF-style models
* Other lightweight open-source LLMs compatible with Cactus

*(Exact compatibility depends on the runtime and model format.)*

---

## 🚀 Getting Started

### Prerequisites

* Flutter SDK
* Android Studio / Xcode
* A physical device (recommended for performance)

### Run Locally

```bash
flutter pub get
flutter run
```

---

## 🔐 Privacy & Security

* No internet required after model download
* No telemetry
* No user data leaves the device
* Ideal for **private, offline AI use cases**

---

## 🛠️ Use Cases

* Offline AI assistant
* Private note summarization
* Local code or text generation
* AI experiments on mobile hardware

---

## 📌 Project Status

> **Active development**
> APIs, supported models, and performance optimizations are evolving.

---

## 📄 License

MIT License

---

## 🙌 Acknowledgements

* Flutter
* Cactus runtime
* Open-source LLM community
