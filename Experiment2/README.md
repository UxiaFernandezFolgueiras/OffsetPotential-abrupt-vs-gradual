# Experiment 2 — Gradual Fade-out

This folder contains the scripts and data for Experiment 2, in which emotional visual stimuli 
(positive, negative, neutral) disappeared gradually via a fade-out procedure (250 ms).

## Contents

```
Experiment2/
├── Stimulation/          Psychtoolbox task with fade-out (exotimes*Fade.m, easing.m, getaplha.m)
├── Analysis/             Preprocessing, grand averages and auxiliary files
├── LIMO-EEG/             Mass univariate ERP analyses
└── Data/
    ├── Behavioral_data/  RT_fade.mat, ERR_fade.mat
    └── EEG_data/         s1eeg.mat … s42eeg.mat
```

### Stimulation/
Stimulation scripts written in MATLAB (Psychtoolbox). These scripts run the CDTD task 
with a gradual fade-out offset. The main script is `exotimesFade.m`, which calls the `exotimes_*Fade.m` functions. The fade-out is computed with `getaplha.m` and `easing.m` (circular ease-out function from the matlab-easing library).

### Analysis/
Analysis scripts written in MATLAB (FieldTrip):
- `Preprocessing-Experiment2Fade.m`: EEG preprocessing pipeline (filtering, ICA, epoching, artifact rejection, channel interpolation). Uses `lab8_trialfun.m` for trial definition.
- `GrandAverages_exotimesFade.m`: individual averages and grand averages.
- Auxiliary files: `biosemi64.lay` (layout), `elec1005.mat`, `davg_biosemi64.mat`, `electrovecinos.mat` and `equicondpulsoFade.mat`.

### LIMO-EEG/
Mass univariate analyses of the ERPs with LIMO EEG. `limo_e2_correr.m` runs the three steps in order:
  1. `limo_e2_01_export_exp2.m`: exports each participant's single trials retained after preprocessing from FieldTrip to EEGLAB, in BIDS folder structure.
  2. `limo_e2_02_primer_nivel_exp2.m`: creates the EEGLAB STUDY (3 conditions: positive, negative, neutral) and fits the first-level GLM (OLS) to each participant's single trials.
  3. `limo_e2_03_segundo_nivel_exp2.m`: second-level analyses. Tests the effect of Emotion and the three pairwise contrasts (two-level repeated-measures ANOVAs, equivalent to paired t-tests), with 1000 bootstraps and maximum-statistic correction, in the 416–510 ms window reported in the article.
  - `biosemi64.xyz`: 3-D coordinates of the 64 BioSemi electrodes (same channel order as the data), used as the channel montage (`montaje`) in step 1.

### Data/
Data of the 42 participants, as MATLAB `.mat` files.

#### EEG Data (`Data/EEG_data/`)
Individual averaged ERP data are provided as one `.mat` file per participant (`s1eeg.mat` … `s42eeg.mat`). Each file contains the matrix `average`, a 3-D matrix with the following dimensions:

- Dim 1 — channel (N<sub>channels</sub> = 64)
- Dim 2 — time (N<sub>time</sub> = 563; from −200 to 900 ms)
- Dim 3 — condition (N<sub>conditions</sub> = 3)

Conditions:

1. Pos
2. Neg
3. Neu

Channel labels (same for both experiments):

```
{'Fp1', 'AF7', 'AF3', 'F1', 'F3', 'F5', 'F7', 'FT7', 'FC5', 'FC3', 'FC1', 'C1', 'C3', 'C5', 'T7', 'TP7', 'CP5', 'CP3', 'CP1', 'P1', 'P3', 'P5', 'P7', 'P9', 'PO7', 'PO3', 'O1', 'Iz', 'Oz', 'POz', 'Pz', 'CPz', 'Fpz', 'Fp2', 'AF8', 'AF4', 'AFz', 'Fz', 'F2', 'F4', 'F6', 'F8', 'FT8', 'FC6', 'FC4', 'FC2', 'FCz', 'Cz', 'C2', 'C4', 'C6', 'T8', 'TP8', 'CP6', 'CP4', 'CP2', 'P2', 'P4', 'P6', 'P8', 'P10', 'PO8', 'PO4', 'O2'}
```

Please contact [uxia.fernandez@uam.es](mailto:uxia.fernandez@uam.es) for any questions or to request individual trial data.

#### Behavioral Data (`Data/Behavioral_data/`)
`RT_fade.mat` (mean reaction times, ms) and `ERR_fade.mat` (error rates, proportion): matrices of 42 participants × 3 conditions (Pos, Neg, Neu).


## Requirements
- MATLAB R2020b or later
- Psychtoolbox 3 (stimulation)
- FieldTrip and EEGlab (analysis)
- EEGLAB 2022.1 with the LIMO EEG plug-in, version 4.2.1 (statistical analyses)
