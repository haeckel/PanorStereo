# PanorStereo 🌐✨

[![Version](https://img.shields.io/badge/version-0.6.1-brightgreen.svg)](https://panorstereo.p-media.jp/)
[![Status](https://img.shields.io/badge/status-Early%20Development-amber.svg)](#development-status)
[![Platform](https://img.shields.io/badge/platform-macOS%2027.0+-lightgrey.svg)](https://apple.co/macos)
[![Technology](https://img.shields.io/badge/tech-360%C2%B0%20Equirectangular%20%7C%20DAP%201536x768%20%7C%20Little%20Planet%20%7C%20Gururin%20Cinematography-blue.svg)](https://panorstereo.p-media.jp/)

**PanorStereo** is a specialized macOS creative studio application designed to transform monocular 360° Equirectangular (ERP) panorama photos into pristine, high-fidelity stereoscopic 3D and immersive VR media using state-of-the-art panoramic AI depth estimation and Apple Silicon native Metal rendering.

> [!WARNING]
> **Early Development Status & User Participation / 開発初期段階のお知らせ**
> **PanorStereo** is currently under **active development** and in an **early stage of development** (現在開発中・特に開発初期段階). Users who download and use this application are participating in **improving the app's specifications and debugging** (アプリの仕様向上およびデバッグ作業へのご協力). Please expect potential instability, unexpected bugs, and breaking changes to features or UI as development evolves.

Designed as the panoramic companion in the **StereoStudio Labs** family (alongside **ViewStereo**, **2DtoStereo**, **SplatStereo**, and **DepthStereo**), **PanorStereo preserves 100% of your ultra-high-resolution 360° panorama image quality** without degradation or resampling blur, driving interactive spherical projection, dynamic Little Planet / Tunnel View cinematography, and Omni-directional Stereo (ODS) synthesis with pixel-accurate metric depth maps.

---

## 🚀 Key Features

### 👑 v0.6.1 New: Apple Depth Pro 2 H+ & 720p Inference, 360° ERP Wrap-Around Patch Fusion, `DAP 360°` `.scaleFill` Fix & Runtime Status Accuracy
- **Apple Depth Pro 2 H+ ＆ 高精細 720p 推論 (`res_1280x720`)**: 最上位モデル `Depth Pro 2 H+`（`depthpro2-h_w4.mlpackage` / Apple AMLR 非商用・研究目的）と 720p Multi-function 推論トグルを追加しました。
- **360° ERP パッチ融合＆ `DAP 360°` 安定化**: 水平循環 4 パッチ融合・破綻パッチ棄却ゲート・北極近傍収束を実装し、`DAP 360°` の `.scaleFill` 化と明示選択時の単体推論尊重により 6 時・12 時シームと天頂破綻を根絶しました。
- **`MLState` 修正 ＆ 実稼働ステータス表示厳密化**: パッチ間・モデル切替時の `MLState` 混入を防止し、インスペクタ右下の稼働表示を実際の `lastSourceType`（フォールバック先を含む）基準へ厳密化しました。

### 🌟 v0.6.0 New: 1600px `highResTileMode` ROI LaMa, 2-Layer LDI Color Unmixing & macOS 27.0+ Native Foundation
- **1600px `highResTileMode` ROI LaMa ＆ 2 層 LDI 前景 Color Unmixing**: 360° 全天球ラップアラウンド対応の 2 層 LDI パイプラインに `StereoStudioCore v1.1.0` の高解像度 ROI LaMa インペインティングと前景ソフト境界 Color Unmixing を導入し、視点移動時のエッジハローと背景破綻を低減しました。
- **`macOS 27.0+` ネイティブ基盤統一（`Edition: 2026.12 · macOS 27 Native`）**: 全ターゲット（本体＋QuickLook 拡張）を `macOS 27.0+`（Apple Silicon）へ統一し、OS ガード付き自動アップデートチャネル（`update-macos27.json`）へ移行しました（`macOS 14〜26` 最終互換版 `v0.5.2` はアーカイブ維持）。
- **XCTest スモークテスト基盤整備**: `PanorStereoTests` スモークテストおよびユニットテスト起動ガードを追加しました。

### 🎯 v0.5.2 New: Unified ColorSync-Bypass 16-bit RGB+D / External Depth Decoding & StereoStudioCore Sync
- **ColorSync-Bypass 16-bit Depth Decoding**: Unified 16-bit RGB+D reception and external depth map loading via `RGBDImageCodec.extractNormalizedDisparity` for distortion-free 16-bit handoff.
- **StereoStudioCore Sync & Localization Cleanup**: Synced with the latest `StereoStudioCore` and deduplicated EN/JA localization keys.

### 📖 v0.5.1 New: Bilingual In-App Help Switcher & Documentation Sync (`StudioDocumentationSupport`)
- **Bilingual In-App Help & Language-Aware Online Manual**: Added a Japanese/English language picker and language-aware online manual button to `StereoStudioCore`'s `HelpView`, and unified Help menu links.
- **5-App Family Documentation Sync**: Updated `README.md`, built-in help (ja/en), and online docs to reflect the 5-app StereoStudio Labs family and shared model hub.

### ✨ v0.5.0 New: 2026.12 Shared Model Hub Milestone (`StereoStudioCore v1.0.0`)
- **Unified 5-App Shared AI Model Hub**: Updated to `StereoStudioCore v1.0.0` with automatic discovery of the cross-app shared AI model folder (`~/Library/Application Support/StereoStudio/Models/`), `2DtoStereo` cross-app compatibility, and the `2026.12 · Shared Model Hub` edition label in the About window.

### ✨ v0.4.6 New: 360° Wrap-Around LaMa AI Background Inpainting 2-Layer LDI
- **LaMa AI背景インペイント2層分離**: Added a toggle under 2-Layer LDI edge separation mode in Depth Inspector with automatic 360° equirectangular wrap-around handling via `StereoStudioCore` (`StudioCleanPlateGenerator`). Automatically falls back to immediate Push-Pull baseline inpainting when disabled or when the LaMa model is not installed.
- **Per-Frame 3D Export & Spatial Transitions (v0.4.2–v0.4.5)**: Added `PanorStereoPerFrame3DExporter`, spatial keyframe boundary cross-fading (`BookmarkAnimationEngine`), differential drone dolly (`droneDolly`), dual crystal ball mode (`crystalBallIntensity`), LR/RL border customization, and Studio Handoff URL scheme support.

### ✨ Next-Gen Apple Depth Pro 2 (Core ML) Suite (New in v0.3.3)
- **Apple Depth Pro 2 Integration**: Bundled and on-demand support for Small (~51MB, ultra-fast / video stable), Base (~188MB, balanced / video stable), and Large (~891MB, ultra-sharp / video stable) Core ML models combining temporal video consistency with metric depth.
- **Robust Percentile Disparity Normalization**: Clamps 2%-98% outliers to eliminate extreme depth artifacts for high-fidelity spatial panorama reconstruction.
- **Expanded Depth Inspector & Settings UI**: Added Depth Pro 2 variants to the Depth Visualization Inspector panel and App Settings.

### 🌐 Extended Camera Distance & 360° ERP Stereo Export (v0.3.1–v0.3.2)
- **Full-Range Camera Distance (0–1212)**: Pull continuously from inside the sphere center (`0`) through the sphere surface (`500`) and Gururin standard (`606`) out to Little Planet view (`1212`), backed by unified Metal shader normalization.
- **360° ERP Video Export with Inspector Stereo Modes**: Export 360° Equirectangular 3D videos in your active stereo mode (SBS, Half-SBS, LR/RL, Interlaced, Dubois/Color/Gray Anaglyph, 2D, and Depth), alongside enhanced `fovStereoScale` parallax scaling and 32-step raymarching precision.

### 🔄 Panoramic Motion Presets & Video Styles (Refined in v0.3.0)
- **Flawless 360° Spherical Motion**: Full mathematical synchronization between spherical Yaw/Pitch coordinates and 3D camera vectors ensures smooth, continuous playback of 360° Horizontal Orbit, 360° Vertical Flip, 360° Barrel Roll, Swings, and organic breathing presets.
- **Fixed Panoramic Animation**: Restored full keyframe animation dynamics under 360° equirectangular projection mode.

### 🧩 StereoStudioCore & Cross-Series Workflow (New in v0.2.0)
- **Unified Engine Integration**: Deep integration with the modular `StereoStudioCore` framework, sharing core spatial media exporters (Spatial Photo, Portrait Depth HEIC, Stereo Video rendering), precision stereoscopic ergonomics calculations, and dirty tracking across the Spatial Creative Studio Trilogy.
- **Cross-Series Model Sharing**: Automatically discovers and reuses downloaded Core ML models across `PanorStereo`, `DepthStereo`, and `SplatStereo`.
- **Direct RGB+D PNG Import (`*_rgbd.png`)**: Automatically separates side-by-side color and 16-bit lossless depth maps on import without triggering redundant AI inference.
- **Cross-Series Studio Preset Clipboard (`⌘⌥C` / `⌘⌥V`)**: Copy and paste stereo calibration, depth curve, and color settings seamlessly between apps.
- **Brand-Unified Studio Components**: Standardized About and Help views seamlessly matching the Dark-First creative studio aesthetic.

### 🌐 360° Equirectangular Panoramic Pipeline
- **Native Equirectangular (2:1) Ingestion**: Directly loads panoramic photos from RICOH THETA, Insta360, GoPro MAX, DSLR pano-heads, and AI-generated equirectangular imagery (JPEG, PNG, HEIC, TIFF, WebP).
- **Seamless Boundary Wrapping**: Eliminates seam discontinuities at the ±180° meridian, ensuring a perfectly continuous 360° view with zero visual tearing.
- **Instant Projection Switching**: Toggle between **🌐 360° Spherical Projection**, **🗺️ Equirectangular Flat Map**, or **Automatic Aspect Detection**.

### 🎥 Gururin-Style Panorama Cinematography & Little Planet (New in v0.1.0)
- **Comprehensive 4-DOF Camera Framing**:
  - **Yaw & Pitch Navigation**: Smooth full-sphere camera panning (Yaw 0°–360°, Pitch -90°–+90°).
  - **View-Axis Roll**: Rotate the camera around the viewing direction (-180° to +180°) for dynamic tilt angles and drone-style barrel rolls.
  - **Full-Range FOV (1.0° to 175.0°)**: Seamless transition from ultra-telephoto focus to extreme fisheye wide-angle shots.
  - **Camera Distance & Little Planet (3D Globe)**: Pull the camera back beyond the sphere surface (Distance 0.00 to 2.00+) to unlock convex **Little Planet** (exterior globe) and concave **Tunnel View** (warp tunnel) perspectives.
  - **One-Click Horizon Reset**: Instantly restore level front-facing perspective (`Yaw: 180°, Pitch: 0°, Roll: 0°`).
- **Dedicated 360° Continuous Motion Presets**:
  - **360° Horizontal Orbit**: Smooth continuous rotation around the Y-axis (Clockwise / Counterclockwise).
  - **360° Vertical Flip**: Majestic vertical loop around the camera pitch axis.
  - **360° Barrel Roll**: Mesmerizing roll rotation along the camera sightline.
- **Spherical Slerp Keyframe Interpolation**:
  - Keyframe transitions utilize spherical Slerp rotation around the sphere origin, maintaining constant camera distance and eliminating viewpoint collapse during multi-angle navigation.

### 🎛️ Re-Architected 5-Tab Studio Inspector & Scoped Batch Editing (New in v0.1.0)
- **5 Clean Functional Tabs**: Re-organized into **General (Global)**, **Framing (KF)**, **Motion (KF)**, **Stereo & Depth**, and **Export**.
- **Visual Scope Badges**: Clearly distinguishes global project-wide parameters from keyframe-specific animation states.
- **"Apply to All KF" Batch Actions**: One-click propagation of Framing (Roll, FOV, Distance), Stereo calibration (Focus & Depth), or Color grading across all timeline keyframes while preserving individual look-around orientations.

### 🧠 DAP (Depth Any Panoramas) AI Engine
- **Full-Sphere Single-Pass Inference**: Powered by Insta360 Research Team's foundation model **DAP** (1536×768 resolution), estimating absolute metric depth for the entire panoramic sphere in a single forward pass without tile seams or Poisson blending artifacts.
- **Neural Engine (ANE) Native**: Fully accelerated on Apple Silicon Neural Engine (M1/M2/M3/M4) via Core ML with fast inference and zero resident memory footprint.
- **Robust Percentile Outlier Suppression**: Automatic dynamic range equalization removes extreme glare anomalies from water reflections and direct sunlight while preserving continuous depth gradations from foreground objects to distant skies.
- **Unified Multi-Engine Architecture**: Supports fallback to Apple Depth Pro (1536px), MoGe-2 (ViT-B & ViT-L), and Depth Anything 3 / V2 for planar or ultra-wide inputs.

### ⚡️ Apple Silicon Native Metal Raytracing Shaders
- **Ray-Sphere Intersection Geometry**: Hardware-accelerated analytic raytracing faithfully renders convex outer planetary spheres and concave inner tunnel walls with sub-pixel edge anti-aliasing.
- **Omni-Directional Stereo (ODS)**: Solves the tangential viewing circle problem in 360° stereo synthesis, preventing baseline collapse when looking sideways.
- **Real-Time Stereoscopic Modes**: Parallel (Side-by-Side), Cross-Eye, Anaglyph (Dubois, Color, Red-Cyan), Interlaced, and Real-Time Z-Depth map preview (`S` key shortcut).

### 📁 Unified `.pstereo` Project Format & Quick Look
- **Non-Destructive Project Preservation**: Saves panoramic depth data, camera positions, FOV settings, and stereo calibration non-destructively in `.pstereo`.
- **PanorStereoThumbnail Extension**: Native macOS Quick Look and Finder thumbnail provider for instant project previews.

---

## 🛠️ Architecture

```mermaid
flowchart LR
    A["360° ERP Photo<br/>(JPEG / PNG / HEIC)"] --> B["Stage 1<br/>IOSurface CVPixelBuffer<br/>Aspect & FOV Detector"]
    B --> C["Stage 2 Metal Preprocess<br/>Spherical UV Map & Downsampling"]
    C --> D["Stage 3 Core ML Inference<br/>DAP (1536×768 Metric Depth)"]
    D --> E["Stage 4 Metal Shaders<br/>Seam Blending + Robust Norm<br/>ODS Tangential Stereo"]
    E --> F1["Interactive 360° View<br/>Gururin Spherical Viewport"]
    E --> F2["Stereo Export<br/>SBS / Top-Bottom / Anaglyph"]
    E --> F3["Lossless Depth Export<br/>16-bit Grayscale Depth & RGB+D"]
```

---

## 📦 System Requirements

- **Operating System**: **macOS 27.0 or later** (Apple Silicon Required)
  - *For macOS 14 (Sonoma) – macOS 26 (Tahoe) users, the frozen final compatible release **`v0.5.2`** remains available on the [Official Website](https://panorstereo.p-media.jp/#download) and GitHub Releases.*
- **Hardware**: Apple Silicon Mac (M1 / M2 / M3 / M4, Pro / Max / Ultra)
- **Memory**: 8 GB RAM minimum (16 GB+ recommended for large panoramas)
- **Display**: Compatible with standard Mac displays, Apple Studio Display, and Pro Display XDR

---

## 🚀 Getting Started

1. **Launch PanorStereo**: Open `PanorStereo.app`.
2. **Import a 360° Panorama**: Drag and drop any 2:1 equirectangular photo into the window.
3. **AI Depth Estimation**: Select **DAP Panorama 360° (1536x768)** from the Depth Engine menu to infer metric depth.
4. **Explore the 360° Scene**: Click and drag to look around in any direction. Adjust the FOV slider to zoom in or widen your perspective.
5. **Stereo & Depth Export**: Choose your preferred display mode (Parallel, Anaglyph, or Top-Bottom) and export high-resolution stereoscopic files or 16-bit depth maps.

---

## 🎨 StereoStudio Labs 5-App Family

PanorStereo is part of the 5-app Apple Silicon native stereoscopic studio suite built on `StereoStudioCore`:

| Studio | Theme Color | Focus & Pipeline | Official Website |
| :--- | :--- | :--- | :--- |
| **ViewStereo** | 🟠 Amber Gold | Core Hub · 19th-Century Stereoview Restoration & Alignment | [https://viewstereo.p-media.jp/](https://viewstereo.p-media.jp/) |
| **2DtoStereo** | 🔵 Sky Blue | Dedicated AI 2D-to-3D Photo & Video Spatial Conversion | [https://2dtostereo.p-media.jp/](https://2dtostereo.p-media.jp/) |
| **SplatStereo** | 🔴 Red | 3D Gaussian Splatting & Free-viewpoint Synthesis | [https://splatstereo.p-media.jp/](https://splatstereo.p-media.jp/) |
| **DepthStereo** | 🟢 Green | 2.5D Monocular AI Metric Depth & Spatial Video | [https://depthstereo.p-media.jp/](https://depthstereo.p-media.jp/) |
| **PanorStereo** | ⚪️ White | 360° Equirectangular Panoramic AI Depth & ODS Stereo | [https://panorstereo.p-media.jp/](https://panorstereo.p-media.jp/) |

---

## 📄 License & Third-Party Credits

PanorStereo is built on Apple Silicon native technologies and respects open-source community research:
- **DAP (Depth Any Panoramas)**: Insta360 Research Team (CC BY-NC 4.0).
- **MoGe-2**: Microsoft Research (MIT License).
- **Depth Anything 3 & V2**: ByteDance Seed & TikTok / HKUST (Apache-2.0 / CC BY-NC 4.0).
- See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for full license details.

---

© 2026 PanorStereo Project. All rights reserved.
