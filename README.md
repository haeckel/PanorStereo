# PanorStereo 🌐✨

[![Version](https://img.shields.io/badge/version-0.0.1-orange.svg)](https://panorstereo.p-media.jp/)
[![Platform](https://img.shields.io/badge/platform-macOS%2014.0+-lightgrey.svg)](https://apple.co/macos)
[![Technology](https://img.shields.io/badge/tech-360%C2%B0%20Equirectangular%20%7C%20DAP%201536x768%20%7C%20Metal%20ODS%20%7C%20Gururin%20Viewer-brightgreen.svg)](https://panorstereo.p-media.jp/)

**PanorStereo** is a specialized macOS creative studio application designed to transform monocular 360° Equirectangular (ERP) panorama photos into pristine, high-fidelity stereoscopic 3D and immersive VR media using state-of-the-art panoramic AI depth estimation and Apple Silicon native Metal rendering.

Designed as the panoramic companion to DepthStereo and SplatStereo, **PanorStereo preserves 100% of your ultra-high-resolution 360° panorama image quality** without degradation or resampling blur, driving interactive spherical projection and Omni-directional Stereo (ODS) synthesis with pixel-accurate metric depth maps.

---

## 🚀 Key Features

### 🌐 360° Equirectangular Panoramic Pipeline
- **Native Equirectangular (2:1) Ingestion**: Directly loads panoramic photos from RICOH THETA, Insta360, GoPro MAX, DSLR pano-heads, and AI-generated equirectangular imagery (JPEG, PNG, HEIC, TIFF, WebP).
- **Seamless Boundary Wrapping**: Eliminates seam discontinuities at the ±180° meridian, ensuring a perfectly continuous 360° view with zero visual tearing.
- **Instant Projection Switching**: Toggle between **🌐 360° Spherical Projection**, **🗺️ Equirectangular Flat Map**, or **Automatic Aspect Detection**.

### 🧠 DAP (Depth Any Panoramas) AI Engine
- **Full-Sphere Single-Pass Inference**: Powered by Insta360 Research Team's foundation model **DAP** (1536×768 resolution), estimating absolute metric depth for the entire panoramic sphere in a single forward pass without tile seams or Poisson blending artifacts.
- **Neural Engine (ANE) Native**: Fully accelerated on Apple Silicon Neural Engine (M1/M2/M3/M4) via Core ML with fast inference and zero resident memory footprint.
- **Robust Percentile Outlier Suppression**: Automatic dynamic range equalization removes extreme glare anomalies from water reflections and direct sunlight while preserving continuous depth gradations from foreground objects to distant skies.
- **Unified Multi-Engine Architecture**: Supports fallback to Apple Depth Pro (1536px), MoGe-2 (ViT-B & ViT-L), and Depth Anything 3 / V2 for planar or ultra-wide inputs.

### 🧭 Gururin-Style Interactive Spherical Viewer
- **Intuitive Mouse-Drag Navigation**: Smooth full-sphere camera panning (Yaw 0°–360°, Pitch -90°–+90°) directly in the viewport.
- **Interactive Field of View (FOV)**: Precision slider (15° to 150°, default 75°), instant ResetButton, and direct numeric input.
- **One-Click Viewport Reset**: Quickly restore default orientation with the `視点リセット` button.

### ⚡️ Apple Silicon Native Metal Rendering
- **Omni-Directional Stereo (ODS)**: Solves the tangential viewing circle problem in 360° stereo synthesis, preventing baseline collapse when looking sideways.
- **Real-Time Stereoscopic Modes**: Parallel (Side-by-Side), Cross-Eye, Anaglyph (Dubois, Color, Red-Cyan), Interlaced, and Real-Time Z-Depth map preview (`S` key shortcut).
- **Dynamic Floating Window (DFW)**: Precision convergence calibration, parallax telemetry, and ergonomic safety limiters.

### 📁 Unified `.pstereo` Project Format & Quick Look
- **Non-Destructive Project Preservation**: Saves panoramic depth data, camera positions, FOV settings, and stereo calibration non-destructively in `.pstereo` (with backward compatibility for `.dstereo`).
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

- **Operating System**: macOS 14.0 (Sonoma) or macOS 15.0+ (Sequoia)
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

## 📄 License & Third-Party Credits

PanorStereo is built on Apple Silicon native technologies and respects open-source community research:
- **DAP (Depth Any Panoramas)**: Insta360 Research Team (CC BY-NC 4.0).
- **MoGe-2**: Microsoft Research (MIT License).
- **Depth Anything 3 & V2**: ByteDance Seed & TikTok / HKUST (Apache-2.0 / CC BY-NC 4.0).
- See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for full license details.

---

© 2026 PanorStereo Project. All rights reserved.
