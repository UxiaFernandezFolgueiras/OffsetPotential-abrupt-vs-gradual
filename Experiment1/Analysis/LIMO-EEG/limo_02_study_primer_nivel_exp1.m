%% LIMO — Paso 2: STUDY, diseño y primer nivel (Exp. 1)
% Basado en el tutorial oficial de LIMO (Wakeman & Henson, 3x3 Faces x Repetition):
%  - una sola variable categórica 'type' con las 9 condiciones
%  - primer nivel: un beta por condición y sujeto (+ la constante)
%  - después, en el segundo nivel, el ANOVA 3x3 se arma agrupando esos betas

clear; clc
addpath('C:\toolbox\eeglab2022.1');
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab('nogui');

ruta_sets = 'C:\LIMO_exotimes\Exp1\sets_bids\';   % <-- misma que ruta_out del paso 1

%% 1. Crear el STUDY con los 44 .set
files = dir(fullfile(ruta_sets, 'sub-*', 'eeg', 'sub-*_task-cdtd_eeg.set'));   % estructura BIDS: sub-S26\eeg\
fprintf('%d archivos .set\n', numel(files));    % deben ser 44
cmd = cell(1, numel(files));
for i = 1:numel(files)
    suj = extractBetween(files(i).name, 'sub-', '_task');
    suj = suj{1};                                % p. ej. 'S35'
    % LIMO espera estructura BIDS completa: sujeto 'sub-S35' y el .set dentro de
    % sub-S35\eeg\. Si no, nombra sus archivos de una forma y los busca de otra
    % (Yr.mat vs sub-S35_desc-Yr.mat) y su comprobación da FAILED.
    cmd{i} = {'index', i, 'load', fullfile(files(i).folder, files(i).name), 'subject', ['sub-' suj]};
end
STUDY = []; ALLEEG = [];
[STUDY, ALLEEG] = std_editset(STUDY, ALLEEG, 'name', 'OP_Exp1', 'task', 'CDTD', ...
    'commands', cmd, 'updatedat', 'off', 'savedat', 'off', 'rmclust', 'off');
[STUDY, ALLEEG] = std_checkset(STUDY, ALLEEG);

%% 2. Diseño: una variable con las 9 condiciones, en este orden
condiciones = {'pos_125','neg_125','neu_125', ...
               'pos_250','neg_250','neu_250', ...
               'pos_500','neg_500','neu_500'};
STUDY = std_makedesign(STUDY, ALLEEG, 1, 'name', 'EmoxDur', 'delfiles', 'off', ...
    'defaultdesign', 'off', 'variable1', 'type', 'values1', condiciones, ...
    'vartype1', 'categorical', 'subjselect', STUDY.subject);

% COMPROBACIÓN IMPORTANTE: el orden de los betas sigue el orden de estos valores.
disp('Orden de las condiciones en el diseño (= orden de los betas 1-9):')
disp(STUDY.design(1).variable(1).value)

[STUDY, ALLEEG] = pop_savestudy(STUDY, ALLEEG, 'filename', 'OP_Exp1.study', 'filepath', ruta_sets);

%% 3. Precomputar los ERP guardando los ensayos individuales
% Ojo al espacio en disco: se crea un archivo .daterp por sujeto con todos sus ensayos.
[STUDY, ALLEEG] = std_precomp(STUDY, ALLEEG, {}, 'savetrials', 'on', 'interp', 'on', ...
    'recompute', 'on', 'erp', 'on', 'erpparams', {'rmbase', [-200 0]}, ...
    'spec', 'off', 'ersp', 'off', 'itc', 'off');

%% 4. Primer nivel de LIMO
% OLS: el tutorial recomienda WLS solo cuando hay más ensayos que puntos temporales;
% aquí hay ~316 ensayos por sujeto y 615 puntos, así que OLS (como Hudson et al., 2021).
STUDY = pop_limo(STUDY, ALLEEG, 'method', 'OLS', 'measure', 'daterp', ...
    'timelim', [0 1000], 'erase', 'on', 'splitreg', 'off', 'interaction', 'off');   % época analizada: 0-1000 ms (sin línea base)

[STUDY, ALLEEG] = pop_savestudy(STUDY, ALLEEG, 'savemode', 'resave');

%% 5. Dónde queda todo
% - Una carpeta de LIMO por sujeto (Betas.mat, LIMO.mat, ...).
% - En la carpeta del STUDY, una carpeta 'LIMO_OP_Exp1' con la lista de archivos
%   de betas: Beta_files_EmoxDur_GLM_Channels_Time_OLS.txt  (la usa el segundo nivel)
d = dir(fullfile(ruta_sets, '**', 'Beta_files_*.txt'));   % LIMO la guarda dentro de derivatives\LIMO_OP_Exp1
for k = 1:numel(d), fprintf('%s\n', fullfile(d(k).folder, d(k).name)); end
