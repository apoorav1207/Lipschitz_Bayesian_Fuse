# Enhanced Low-Light Image Fusion through Multi-Stage Processing with Bayesian Analysis and Quadratic Contrast Function

[![Published in Scientific Reports](https://img.shields.io/badge/Published%20in-Scientific%20Reports-blue)](https://www.nature.com/articles/s41598-024-67502-y)
[![DOI](https://img.shields.io/badge/DOI-10.1038%2Fs41598--024--67502--y-green)](https://doi.org/10.1038/s41598-024-67502-y)
[![MATLAB](https://img.shields.io/badge/Language-MATLAB-orange)](https://www.mathworks.com/products/matlab.html)
[![License](https://img.shields.io/badge/License-Research%20Use-yellow)](#license)

This repository contains the official MATLAB implementation of the infrared and visible image fusion algorithm presented in our paper published in **Scientific Reports (Nature)**.

> **Sharma, A.M., Vig, R., Dogra, A. et al.** *Enhanced low-light image fusion through multi-stage processing with Bayesian analysis and quadratic contrast function.* Sci Rep **14**, 16987 (2024). https://doi.org/10.1038/s41598-024-67502-y

---

## 📋 Table of Contents

- [Overview](#overview)
- [Key Contributions](#key-contributions)
- [Algorithm Pipeline](#algorithm-pipeline)
  - [Stage 1: Pre-Processing (Image Enhancement)](#stage-1-pre-processing-image-enhancement)
  - [Stage 2: Image Decomposition using Lipschitz Constraints](#stage-2-image-decomposition-using-lipschitz-constraints)
  - [Stage 3: Fusion of Base and Detail Layers](#stage-3-fusion-of-base-and-detail-layers)
  - [Stage 4: Final Image Reconstruction](#stage-4-final-image-reconstruction)
- [Repository Structure](#repository-structure)
- [Requirements](#requirements)
- [Usage](#usage)
- [Parameters](#parameters)
- [External Dependencies](#external-dependencies)
- [Dataset](#dataset)
- [Evaluation Metrics](#evaluation-metrics)
- [Results](#results)
- [Citation](#citation)
- [Authors](#authors)
- [License](#license)

---

## Overview

This work introduces an innovative **multi-stage image fusion framework** that integrates **infrared (IR)** and **visible (VIS)** spectrum images to overcome the challenges posed by low-light environments. The method combines:

- **Lipschitz constraint-based two-scale decomposition** for robust separation of base and detail layers
- **Bayesian probabilistic modeling** with multiple likelihood functions (Gaussian, Laplacian, Weibull, and Quadratic Contrast) for intelligent base layer fusion
- **Surface from Shade (SfS) algorithm** (Frankot-Chellappa) for physically plausible detail layer fusion
- **Pre-processing enhancement** using Effective Guided Image Filter (EGIF) and local brightness adjustment

The framework significantly improves edge preservation, detail enhancement, and noise reduction, making it suitable for real-world applications such as **surveillance**, **navigation**, **tracking**, **target detection**, and **remote sensing**.

---

## Key Contributions

1. **Two-Scale Decomposition with Lipschitz Constraints** — A decomposition framework that greatly improves the separation between base and detail layers while preserving and enhancing critical information from both visible and infrared spectrums. The Lipschitz constraint ensures bounded gradient changes, leading to edge-preserving smoothing with minimal artifacts.

2. **Bayesian & Quadratic Contrast-Based Base Layer Fusion** — Four likelihood models (Gaussian, Laplacian, Weibull, and a novel Quadratic Contrast function) are employed within a Bayesian framework to generate posterior probability-based weight maps. The quadratic contrast function specifically excels at extracting IR thermal signatures for enhanced target visibility.

3. **Integration Enforcement via Surface from Shade (SfS)** — The Frankot-Chellappa algorithm is adapted for detail layer fusion, ensuring smoothness, physical plausibility, and integrability of the fused high-frequency components. This is combined with the Choose-Max principle for optimal textural feature preservation.

---

## Algorithm Pipeline

The algorithm operates through a four-stage pipeline:

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        SOURCE IMAGES                                    │
│                   IR Image    VIS Image                                  │
└────────┬──────────────────────────┬─────────────────────────────────────┘
         │                          │
         ▼                          ▼
┌─────────────────┐      ┌──────────────────────┐
│  EGIF Enhancement│      │ Local Brightness      │     STAGE 1
│  (Edge & Texture)│      │ Adjustment            │     Pre-Processing
└────────┬─────────┘      └──────────┬────────────┘
         │                           │
         ▼                           ▼
┌─────────────────────────────────────────────────┐
│      Lipschitz Constraint-Based Decomposition    │     STAGE 2
│                (Two-Scale)                        │     Decomposition
│                                                   │
│   Level 1: I → Base₁ + Detail₁                   │
│   Level 2: Base₁ → Base₂ + Detail₂               │
└──────────┬──────────────────────┬────────────────┘
           │                      │
     Base Layers            Detail Layers
           │                      │
           ▼                      ▼
┌──────────────────┐   ┌──────────────────────┐
│ Bayesian Fusion   │   │ Frankot-Chellappa     │     STAGE 3
│ (Posterior Prob.)  │   │ (SfS Algorithm)       │     Fusion
│                    │   │ + Choose-Max          │
│ Likelihood Options:│   │                       │
│ • Gaussian         │   │                       │
│ • Laplacian        │   │                       │
│ • Weibull          │   │                       │
│ • Quadratic        │   │                       │
│   Contrast (bS)    │   │                       │
└────────┬───────────┘   └──────────┬────────────┘
         │                          │
         ▼                          ▼
┌─────────────────────────────────────────────────┐
│              Fused_Base + Fused_Detail            │     STAGE 4
│                    = Final Fused Image             │     Reconstruction
└──────────────────────────────────────────────────┘
```

### Stage 1: Pre-Processing (Image Enhancement)

- **IR Image Enhancement**: The Effective Guided Image Filter (EGIF) is applied to the infrared image to amplify edge boundaries and enhance textures that are inherently lacking in IR imagery due to lower resolution from longer wavelength operation. EGIF modifies the standard Guided Image Filter (GIF) cost function by introducing local variance weighting, which reduces parameter sensitivity and eliminates halo artifacts.

- **VIS Image Enhancement**: A local brightness adjustment operator (inspired by haze removal techniques) is applied to the visible image to improve evenness of luminance and enhance visibility in low-light regions while maintaining the image's natural appearance.

### Stage 2: Image Decomposition using Lipschitz Constraints

The enhanced images are decomposed into **base layers** (low-frequency, large-scale structures) and **detail layers** (high-frequency, fine textures/edges) using a Lipschitz constraint-based iterative regularization process:

1. **Gradient computation** of the image in both horizontal (Gₓ) and vertical (Gᵧ) directions
2. **Lipschitz gradient computation** — constraining the gradient magnitude using the Lipschitz constant *L*:
   
   ```
   G_L = min(1, L / √(Gₓ² + Gᵧ²))
   ```
   
3. **Regularized update** using Total Variation (TV) regularization:
   
   ```
   I_denoised = I_denoised - λ * (div(G_L · Gₓ, G_L · Gᵧ) + I_denoised - I_original)
   ```
   
4. **Detail layer extraction**: `Detail = Original - Base`

This process is applied **twice** (two-scale decomposition), where the base layer from the first level is further decomposed into a second-level base and detail layer.

**Default Hyperparameters:**
| Parameter | Value | Description |
|-----------|-------|-------------|
| `λ` (lambda) | 0.001 | Regularization parameter |
| `num_iterations` | 2 | Number of optimization iterations |
| `L` | 100 | Lipschitz constant |

### Stage 3: Fusion of Base and Detail Layers

#### Base Layer Fusion (Bayesian Framework)

The base layers are fused using posterior probability-based weight maps derived from likelihood functions within a Bayesian framework:

```
P_IR = (w₁ · R_IR) / (w₁ · R_IR + w₂ · R_VIS)
P_VIS = (w₂ · R_VIS) / (w₁ · R_IR + w₂ · R_VIS)
```

Four likelihood function options are provided:

| Flag | Method | Description |
|------|--------|-------------|
| `'gau'` | Gaussian Likelihood | Uses mean and standard deviation of pixel intensities |
| `'lap'` | Laplacian Likelihood | Employs Laplacian distribution with scale parameter |
| `'we'` | Weibull Likelihood | Uses shape and scale parameters for flexible modeling |
| `'bS'` | Quadratic Contrast Function | **Novel contribution** — amplifies IR signatures through quadratic intensity amplification, creating an HDR-like effect for enhanced target separation |

The **Quadratic Contrast function (`'bS'`)** is the recommended and default method, as it excels at extracting and highlighting infrared thermal signatures.

#### Detail Layer Fusion (Surface from Shade / Frankot-Chellappa)

The detail layers are fused using the **Frankot-Chellappa** (Surface from Shade) algorithm:

1. Detail images are transformed into the **Fourier domain**
2. A **smoothness constraint** is enforced on the reconstructed surface
3. High-frequency components are damped to ensure physical plausibility
4. The surface is reconstructed via **inverse Fourier transform** (solving a Poisson equation)
5. The **Choose-Max** principle is applied: `Da = max(Da₁, Da₂)` to retain the most prominent textural features from both decomposition levels

### Stage 4: Final Image Reconstruction

The final fused image is obtained by **directly adding** the fused base and detail layers without any weight constraints:

```
F = Fused_Base + Fused_Detail
```

---

## Repository Structure

```
LipSchitz_Bayesian_Fuse/
├── README.md                           # This file
├── test_lipschitz_bayesian_fuse.m      # Main script — runs the complete fusion pipeline
├── lipschitz_image.m                   # Lipschitz constraint-based image decomposition
├── test_bayesian_fuse.m                # Bayesian fusion with multiple likelihood options
├── lips_baye_fuse_batch.m              # Batch processing script for multiple image pairs
└── Supplementary_Material/             # Supplementary data from the publication
    ├── Input_Images/                   # Sample IR and VIS image pairs
    ├── Proposed/                       # Fusion results from proposed method
    ├── New_Results/                    # Additional result images
    ├── Quantitative_Result_Plots/      # Quantitative evaluation plots
    └── [Other comparison methods]/     # Results from comparison methods (ADF, CBF, CNN, etc.)
```

### File Descriptions

| File | Description |
|------|-------------|
| `test_lipschitz_bayesian_fuse.m` | **Main entry point.** Orchestrates the full pipeline: enhancement → decomposition → fusion → visualization. |
| `lipschitz_image.m` | Implements Lipschitz constraint-based smoothing for image decomposition. Takes a noisy/input image and returns the smoothed (base) and detail layers. |
| `test_bayesian_fuse.m` | Implements Bayesian fusion framework with support for Gaussian (`'gau'`), Laplacian (`'lap'`), Weibull (`'we'`), Quadratic Contrast (`'bS'`), and hybrid likelihood options. Returns the fused image and posterior probability maps. |
| `lips_baye_fuse_batch.m` | Utility script for batch processing multiple IR-VIS image pairs (expects images named `IR1.png`–`IR38.png` and `VIS1.png`–`VIS38.png`). |

---

## Requirements

- **MATLAB** R2021b or later (tested on MATLAB 2021b)
- **Image Processing Toolbox** (for `imlocalbrighten`, `rgb2gray`, `imguidedfilter`, etc.)
- **Hardware**: Tested on Apple Mac with M2 processor

### External Code Dependencies

The algorithm requires two external MATLAB functions that must be added to your MATLAB path (see [External Dependencies](#external-dependencies)):
1. `demoforegif` — from the EGIF package
2. `frankotchellappa` — Frankot-Chellappa surface integration

---

## Usage

### Single Image Pair Fusion

1. Place your IR and VIS image pair in the working directory (e.g., `IR2.png`, `VIS2.png`).
2. Open `test_lipschitz_bayesian_fuse.m` in MATLAB.
3. Modify the image file names if needed:
   ```matlab
   Ix1 = imread('IR2.png');    % Infrared image
   Ix2 = imread('VIS2.png');   % Visible image
   ```
4. Select the fusion flag (likelihood method):
   ```matlab
   flag = 'bS';  % Options: 'gau', 'lap', 'we', 'bS', 'we_bS', 'gau_we', 'ben'
   ```
5. Run the script. The fused image will be displayed automatically.

### Batch Processing

Use `lips_baye_fuse_batch.m` for processing multiple image pairs:
```matlab
% Expects image pairs named IR1.png/VIS1.png through IR38.png/VIS38.png
% Modify the loop range as needed
for inde = 1:38
    % ... processing pipeline ...
end
```

---

## Parameters

### Pre-Processing Parameters

| Parameter | Default | Range | Description |
|-----------|---------|-------|-------------|
| EGIF radius (`r`) | 8 | Integer > 0 | Local window size for guided filtering |
| EGIF regularization (`ε`) | 0.09 | (0, 1) | Regularization parameter for edge preservation |
| Brightness amount (`a`) | 0.1–0.7 | [0, 1] | Local brightness adjustment (0 = no change, 1 = max brightness) |

### Decomposition Parameters

| Parameter | Default | Range | Description |
|-----------|---------|-------|-------------|
| `λ` (lambda) | 0.001 | (0, 1) | Regularization parameter — controls smoothing weight |
| `num_iterations` | 2 | Integer ≥ 1 | Number of optimization iterations |
| `L` | 100 | L ≥ 0 | Lipschitz constant — controls maximum gradient magnitude |

### Fusion Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `flag` | `'bS'` | Likelihood method for base layer fusion |
| `w1`, `w2` | 1, 1 | Initial weighting factors for IR and VIS images |

> **Note**: The algorithm is designed to have **minimal parameter dependence**. Most parameters can remain at their default values across different datasets, adding to the robustness and versatility of the technique.

---

## External Dependencies

This algorithm uses **two external codes** that must be downloaded separately and added to your MATLAB path:

### 1. EGIF — Effective Guided Image Filtering

The Effective Guided Image Filter (EGIF) is used in the pre-processing stage to enhance edge boundaries and textures in infrared images. It improves upon the conventional Guided Image Filter (GIF) by introducing local variance weighting for better edge preservation.

- **Source**: [https://github.com/bangyuanl/egif](https://github.com/bangyuanl/egif)
- **Function used**: `demoforegif`
- **Reference**: Li, B., & Bhanu, B. *Effective Guided Image Filtering for Contrast Enhancement.* The code modifies the standard GIF cost function parameters using local variance to reduce parameter sensitivity and suppress halos.

### 2. Frankot-Chellappa — Surface Integration from Gradient Fields

The Frankot-Chellappa method is used for detail layer fusion, enforcing integrability by projecting the gradient field onto smooth, continuous, and orthogonal basis functions in the Fourier domain. It solves a Poisson equation to reconstruct a physically plausible surface from the gradient information.

- **Source**: [https://github.com/peterkovesi/PerceptualColourMaps.jl](https://github.com/peterkovesi/PerceptualColourMaps.jl) (Peter Kovesi's implementation) or available via [Amit Agrawal's implementations](https://www.cs.cmu.edu/~amMDL/FrankotChellappa/)
- **Alternative MATLAB implementation**: Available from multiple sources including [rpg_image_reconstruction_from_events repository](https://github.com/uzh-rpg/rpg_image_reconstruction_from_events)
- **Function used**: `frankotchellappa`
- **Reference**: Frankot, R.T. and Chellappa, R., *"A method for enforcing integrability in shape from shading algorithms,"* IEEE Transactions on Pattern Analysis and Machine Intelligence, vol. 10, no. 4, pp. 439–451, 1988.

### Setup Instructions

```bash
# Clone the external dependencies
git clone https://github.com/bangyuanl/egif.git

# Add both to MATLAB path
# In MATLAB:
addpath('path/to/egif');
addpath('path/to/frankotchellappa');
```

---

## Dataset

The algorithm was evaluated on the **TNO Image Fusion Dataset**, a natural scene multi-spectral image dataset widely used in infrared and visible image fusion research.

- **Source**: Available on [figshare.com](https://figshare.com/articles/dataset/TNO_Image_Fusion_Dataset/1008029)
- **Contents**: Contains rich scenes from traffic, roads, and military-relevant scenarios
- **Image types used**: Intensified Visible and Long Infrared (LIR) images
- **Camera systems**: Registered using Athena, DHV, FEL, and TRICLOBS camera systems
- **Format**: Primarily grayscale images with varying resolutions

Sample input images are included in `Supplementary_Material/Input_Images/`.

---

## Evaluation Metrics

The algorithm's performance is evaluated using **eight quantitative metrics**:

| Metric | Abbreviation | What it Measures |
|--------|-------------|------------------|
| Entropy | EN | Richness of unique information/details |
| Mutual Information | MI | How well the fused image incorporates source image information |
| Spatial Frequency | SF | Amount of fine detail and edge sharpness |
| Standard Deviation | SD | Dynamic range and contrast (color/grey-level variation) |
| Visual Information Fidelity | VIF | Preservation of visual information from sources |
| Average Gradient | AG | Average sharpness of edges |
| Image Quality Assessment | Q^ABF | Quality check considering noise and blur |
| Weighted Feature Mutual Information | FMI^W | Preservation of relevant information weighted by source importance |

The proposed method was compared against **23 state-of-the-art techniques** including both traditional and deep learning-based methods, demonstrating superior performance in most evaluation metrics.

---

## Results

The `Supplementary_Material/` directory contains:

- **Input image pairs** used in the experiments
- **Fusion results** from the proposed method and comparison techniques
- **Quantitative evaluation plots** comparing all methods

Comparison methods include: ADF, CBF, CNN, Context_Enh, DCHWT, DWTDE, Deep_Learning_Fusion, FFIF, FPDE, GTF, GoDF, HMSD, IFEVIP, MFMBEMD, MGFF, MST_SR, SAIF, TIF, VSMWLS, and more.

---

## Citation

If you find this work useful in your research, please cite:

```bibtex
@article{sharma2024enhanced,
  title     = {Enhanced low-light image fusion through multi-stage processing with Bayesian analysis and quadratic contrast function},
  author    = {Sharma, Apoorav Maulik and Vig, Renu and Dogra, Ayush and Goyal, Bhawna and Alkhayyat, Ahmed and Kukreja, Vinay and Saikia, Manob Jyoti},
  journal   = {Scientific Reports},
  volume    = {14},
  pages     = {16987},
  year      = {2024},
  publisher = {Nature Publishing Group},
  doi       = {10.1038/s41598-024-67502-y},
  url       = {https://www.nature.com/articles/s41598-024-67502-y}
}
```

---

## Authors

| Author | Affiliation |
|--------|------------|
| **Apoorav Maulik Sharma** | UIET, Panjab University, Chandigarh, India |
| **Renu Vig** | UIET, Panjab University, Chandigarh, India |
| **Ayush Dogra** | Chitkara University Institute of Engineering and Technology, Chitkara University, Rajpura, Punjab, India |
| **Bhawna Goyal** | Department of UCRD, Chandigarh University, Mohali, Punjab, India |
| **Ahmed Alkhayyat** | College of Technical Engineering, The Islamic University, Najaf, Iraq |
| **Vinay Kukreja** | Chitkara University Institute of Engineering and Technology, Chitkara University, Rajpura, Punjab, India |
| **Manob Jyoti Saikia** | Department of Electrical Engineering, University of North Florida, Jacksonville, FL, USA |

**Corresponding Author**: Manob Jyoti Saikia (manob.saikia@unf.edu)

---

## License

This code is provided for **research and academic purposes only**. If you use this code or algorithm in your work, please cite the associated paper. For commercial use, please contact the authors.

---

## Acknowledgments

- The [TNO Image Fusion Dataset](https://figshare.com/articles/dataset/TNO_Image_Fusion_Dataset/1008029) providers
- The authors of the [EGIF (Effective Guided Image Filter)](https://github.com/bangyuanl/egif) implementation
- The authors of the [Frankot-Chellappa](https://ieeexplore.ieee.org/document/3909) surface integration algorithm and its MATLAB implementations

---

<p align="center">
  <b>⭐ If you find this repository helpful, please consider giving it a star! ⭐</b>
</p>
