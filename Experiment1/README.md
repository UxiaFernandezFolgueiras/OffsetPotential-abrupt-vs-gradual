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
  - `biosemi64.xyz`: 3-D coordinates of the 64 BioSemi electrodes (same channel order as the data), used as the channel montage (`montaje`) in step 1.

### Data/
Data of the 44 participants, as MATLAB `.mat` files.

#### EEG Data (`Data/EEG_data/`)
Individual averaged ERP data are provided as one `.mat` file per participant (`s1eeg.mat` … `s44eeg.mat`). Each file contains the matrix `average`, a 3-D matrix with the following dimensions:

- Dim 1 — channel (N<sub>channels</sub> = 64)
- Dim 2 — time (N<sub>time</sub> = 615; from −200 to 1000 ms)
- Dim 3 — condition (N<sub>conditions</sub> = 9)

Conditions:

1. Pos_125
2. Neg_125
3. Neu_125
4. Pos_250
5. Neg_250
6. Neu_250
7. Pos_500
8. Neg_500
9. Neu_500

Channel labels (same for both experiments):

```
{'Fp1', 'AF7', 'AF3', 'F1', 'F3', 'F5', 'F7', 'FT7', 'FC5', 'FC3', 'FC1', 'C1', 'C3', 'C5', 'T7', 'TP7', 'CP5', 'CP3', 'CP1', 'P1', 'P3', 'P5', 'P7', 'P9', 'PO7', 'PO3', 'O1', 'Iz', 'Oz', 'POz', 'Pz', 'CPz', 'Fpz', 'Fp2', 'AF8', 'AF4', 'AFz', 'Fz', 'F2', 'F4', 'F6', 'F8', 'FT8', 'FC6', 'FC4', 'FC2', 'FCz', 'Cz', 'C2', 'C4', 'C6', 'T8', 'TP8', 'CP6', 'CP4', 'CP2', 'P2', 'P4', 'P6', 'P8', 'P10', 'PO8', 'PO4', 'O2'}
```

Please contact [uxia.fernandez@uam.es](mailto:uxia.fernandez@uam.es) for any questions or to request individual trial data.

#### Behavioral Data (`Data/Behavioral_data/`)
`RT_abrupt.mat` (mean reaction times, ms) and `ERR_abrupt.mat` (error rates, proportion): matrices of 44 participants × 9 conditions (Pos_125, Neg_125, Neu_125, Pos_250, Neg_250, Neu_250, Pos_500, Neg_500, Neu_500).


## Requirements
- MATLAB R2020b or later
- Psychtoolbox 3 (stimulation)
- FieldTrip and EEGlab (analysis)
- EEGLAB 2022.1 with the LIMO EEG plug-in, version 4.2.1 (statistical analyses)
