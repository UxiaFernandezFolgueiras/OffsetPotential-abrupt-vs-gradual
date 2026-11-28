# OffsetPotential-abrupt-vs-gradual
Fernández-Folgueiras, U., Veiga-Zarza, E., Kessel, D., Cipriani, G. A., Álvarez, F., Alba, G., &amp; Carretié, L. (under review). Impact of the abrupt offset of emotional stimuli on brain activity.

## Repository structure

This repository contains the stimulation and analysis scripts for two EEG experiments examining the neural processing of emotional stimulus disappearance: Experiment 1 (abrupt offset at 125, 250 and 500 ms) and Experiment 2 (gradual fade-out over 250 ms).
- `Experiment1/` and `Experiment2/`: stimulation (Psychtoolbox), preprocessing (FieldTrip) and ERP analyses (LIMO EEG) of each experiment. The fade-out of Experiment 2 is computed with `getaplha.m` and `easing.m` (circular ease-out function from the matlab-easing library).
- `Comparison/`: comparison between experiments.
  - ERPs: mixed ANOVA over occipital and parieto-occipital electrodes (LIMO EEG).
  - Behavior: aligned rank transform for the Experiment × Emotion mixed ANOVAs (`art_alinear_rangos.R`, input `anovaMixtoConducta.csv`; ANOVAs run in JASP).
  - Robustness of the behavioral results to the RT outlier criterion (`robustez_outliers.m`, output `behavioral_robustness_results.csv`).


## Data

Individual averaged ERP and behavioral data, and trial-level behavioral data (Psychtoolbox output files) are available at: https://osf.io/d26nk/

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
