# Experiment 2 — Gradual Fade-out

This folder contains the scripts for Experiment 2, in which emotional visual stimuli 
(positive, negative, neutral) disappeared gradually via a fade-out procedure (250 ms).

## Contents

### stimulation/
Stimulation scripts written in MATLAB (Psychtoolbox). These scripts run the CDTD task 
with a gradual fade-out offset.

### analysis/
Analysis scripts written in MATLAB (FieldTrip):
- **preprocessing/**: EEG preprocessing pipeline (filtering, ICA, epoching, artifact rejection, channel interpolation)
- **LIMO-EEG/**: Mass univariate analyses of the ERPs with LIMO EEG. `limo_e2_correr.m` runs the three steps in order:
  1. `limo_e2_01_export_exp2.m`: exports each participant's single trials retained after preprocessing from FieldTrip to EEGLAB, in BIDS folder structure.
  2. `limo_e2_02_primer_nivel_exp2.m`: creates the EEGLAB STUDY (3 conditions: positive, negative, neutral) and fits the first-level GLM (OLS) to each participant's single trials.
  3. `limo_e2_03_segundo_nivel_exp2.m`: second-level analyses. Tests the effect of Emotion and the three pairwise contrasts (two-level repeated-measures ANOVAs, equivalent to paired t-tests), with 1000 bootstraps and maximum-statistic correction, in the 416–510 ms window reported in the article.


## Requirements
- MATLAB R2020b or later
- Psychtoolbox 3 (stimulation)
- FieldTrip and EEGlab (analysis)
- EEGLAB 2022.1 with the LIMO EEG plug-in, version 4.2.1 (statistical analyses)
