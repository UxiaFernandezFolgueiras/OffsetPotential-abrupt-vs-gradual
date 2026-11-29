# Experiment 1 — Abrupt Offset

This folder contains the scripts and data for Experiment 1, in which emotional visual stimuli 
(positive, negative, neutral) disappeared abruptly at three durations (125, 250, 500 ms).

## Contents

```
Experiment1/
├── Stimulation/          Psychtoolbox task (exotimes*.m, getKeys.m)
├── Analysis/             Preprocessing, grand averages, plots and auxiliary files
│   └── LIMO-EEG/         Mass univariate ERP analyses
└── Data/
    ├── Behavioral_data/  RT_abrupt.mat, ERR_abrupt.mat
    └── EEG_data/         s1eeg.mat … s44eeg.mat
```

### Stimulation/
Stimulation scripts written in MATLAB (Psychtoolbox). These scripts run the CDTD task. The main script is `exotimes.m`, which calls the `exotimes_*.m` functions (parameters, conditions, durations, randomization, instructions, practice, blocks, triggers and emotional ratings).

### Analysis/
Analysis scripts written in MATLAB (FieldTrip):
- `Preprocessing-Experiment1Abrupt.m`: EEG preprocessing pipeline (filtering, ICA, epoching, artifact rejection, channel interpolation). Uses `lab8_trialfun.m` for trial definition.
- `GrandAverages_exotimesAbrupt.m`: individual averages and grand averages.
- `plot_avg_exotimesAbrupt.m`: plots of the averaged ERPs.
- Auxiliary files: `biosemi64.lay` (layout), `elec1005.mat`, `davg_biosemi64.mat` and `equimat.mat`.
- **LIMO-EEG/**: Mass univariate analyses of the ERPs with LIMO EEG, run in this order:
  1. `limo_01_export_exp1_finales.m`: exports each participant's single trials retained after preprocessing from FieldTrip to EEGLAB, in BIDS folder structure.
  2. `limo_02_study_primer_nivel_exp1.m`: creates the EEGLAB STUDY (9 conditions: 3 emotions × 3 durations) and fits the first-level GLM (OLS) to each participant's single trials.
  3. `limo_07_por_duracion_exp1.m`: second-level analyses. For each duration, within its OP window (D125: 185–385 ms; D250: 310–510 ms; D500: 560–760 ms), tests the effect of Emotion and the three pairwise contrasts (two-level repeated-measures ANOVAs, equivalent to paired t-tests), with 1000 bootstraps and maximum-statistic correction.
  4. `limo_07b_resumen_por_duracion_alfa05.m`: re-evaluates the bootstrap results of the previous step at α = .05 (and at α = .05/3) without recomputing them.

### Data/
Data of the 44 participants, as MATLAB `.mat` files.

- **Behavioral_data/**
  - `RT_abrupt.mat`: variable `RT_abrupt`, 44 × 9 matrix of mean reaction times (ms), one row per participant and one column per condition (3 emotions × 3 durations).
  - `ERR_abrupt.mat`: variable `ERR_abrupt`, 44 × 9 matrix of error rates (proportion), same layout as `RT_abrupt`.
- **EEG_data/**
  - `s1eeg.mat` … `s44eeg.mat`: one file per participant with the variable `average`, the individual averaged ERPs as a 64 channels × 615 time points × 9 conditions matrix (BioSemi 64-channel layout).


## Requirements
- MATLAB R2020b or later
- Psychtoolbox 3 (stimulation)
- FieldTrip and EEGlab (analysis)
- EEGLAB 2022.1 with the LIMO EEG plug-in, version 4.2.1 (statistical analyses)
