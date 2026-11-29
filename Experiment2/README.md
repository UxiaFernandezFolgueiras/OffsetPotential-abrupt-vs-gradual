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

### Data/
Data of the 42 participants, as MATLAB `.mat` files.

- **Behavioral_data/**
  - `RT_fade.mat`: variable `RT_fade`, 42 × 3 matrix of mean reaction times (ms), one row per participant and one column per condition (3 emotions).
  - `ERR_fade.mat`: variable `ERR_fade`, 42 × 3 matrix of error rates (proportion), same layout as `RT_fade`.
- **EEG_data/**
  - `s1eeg.mat` … `s42eeg.mat`: one file per participant with the variable `average`, the individual averaged ERPs as a 64 channels × 563 time points × 3 conditions matrix (BioSemi 64-channel layout).


## Requirements
- MATLAB R2020b or later
- Psychtoolbox 3 (stimulation)
- FieldTrip and EEGlab (analysis)
- EEGLAB 2022.1 with the LIMO EEG plug-in, version 4.2.1 (statistical analyses)
