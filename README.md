# OffsetPotential-abrupt-vs-gradual
Fernández-Folgueiras, U., Veiga-Zarza, E., Kessel, D., Cipriani, G. A., Álvarez, F., Alba, G., &amp; Carretié, L. (under review). Impact of the abrupt offset of emotional stimuli on brain activity.

## Repository structure

This repository contains the stimulation scripts, analysis scripts and data for two EEG experiments examining the neural processing of emotional stimulus disappearance: Experiment 1 (abrupt offset at 125, 250 and 500 ms) and Experiment 2 (gradual fade-out over 250 ms).

```
OffsetPotential-abrupt-vs-gradual/
├── Experiment1/              Abrupt offset (see Experiment1/README.md)
│   ├── Stimulation/          Psychtoolbox task
│   ├── Analysis/             FieldTrip preprocessing, grand averages and plots
│   │   └── LIMO-EEG/         Mass univariate ERP analyses (LIMO EEG)
│   └── Data/
│       ├── Behavioral_data/  RT_abrupt.mat, ERR_abrupt.mat (44 participants)
│       └── EEG_data/         s1eeg.mat … s44eeg.mat (individual averaged ERPs)
├── Experiment2/              Gradual fade-out (see Experiment2/README.md)
│   ├── Stimulation/          Psychtoolbox task with fade-out
│   ├── Analysis/             FieldTrip preprocessing and grand averages
│   ├── LIMO-EEG/             Mass univariate ERP analyses (LIMO EEG)
│   └── Data/
│       ├── Behavioral_data/  RT_fade.mat, ERR_fade.mat (42 participants)
│       └── EEG_data/         s1eeg.mat … s42eeg.mat (individual averaged ERPs)
├── ComparisonExp1Exp2/       Comparison between experiments
└── Supplementary_Material.docx   Supplementary material of the article
```

- `Experiment1/` and `Experiment2/`: stimulation (Psychtoolbox), preprocessing (FieldTrip) and ERP analyses (LIMO EEG) of each experiment, plus the data of each experiment in `Data/`. The fade-out of Experiment 2 is computed with `getaplha.m` and `easing.m` (circular ease-out function from the matlab-easing library).
- `ComparisonExp1Exp2/`: comparison between experiments.
  - Behavior: aligned rank transform for the Experiment × Emotion mixed ANOVAs (`art_alinear_rangos.R`, input `anovaMixtoConducta.csv`; ANOVAs run in JASP).
  - Robustness of the behavioral results to the RT outlier criterion (`robustez_outliers.m`, output `behavioral_robustness_results.csv`).
- `Supplementary_Material.docx`: supplementary material of the article (e.g., time course of the gradual fade-out in Experiment 2, Supplementary Figure S1 and Table S1).


## Data

Each experiment folder includes a `Data/` folder with two subfolders (MATLAB `.mat` files):

| Folder | Experiment 1 (abrupt) | Experiment 2 (fade) |
|---|---|---|
| `Behavioral_data/` | `RT_abrupt.mat`, `ERR_abrupt.mat`: 44 participants × 9 conditions (3 emotions × 3 durations) | `RT_fade.mat`, `ERR_fade.mat`: 42 participants × 3 conditions (3 emotions) |
| `EEG_data/` | `s1eeg.mat` … `s44eeg.mat`: one file per participant, variable `average` (64 channels × 615 time points × 9 conditions) | `s1eeg.mat` … `s42eeg.mat`: one file per participant, variable `average` (64 channels × 563 time points × 3 conditions) |

`RT_*` contains mean reaction times (ms) and `ERR_*` error rates (proportion), per participant (rows) and condition (columns). See each experiment's README for details.

## Stimuli

Emotional images belong to the EMSelec subset of the EmoMadrid database (Carretié et al., 2019): https://www.psicologiauam.es/CEACO/EmoMadrid.htm

## Requirements
- MATLAB R2020b or later
- Psychtoolbox 3 (stimulation scripts)
- FieldTrip and EEGLAB 2022.1 (preprocessing)
- LIMO EEG 4.2.1 (ERP analyses)
- R (aligned rank transform; base R only)
- JASP 0.19.3 (behavioral ANOVAs)

## Contact
uxia.fernandez@uam.es
