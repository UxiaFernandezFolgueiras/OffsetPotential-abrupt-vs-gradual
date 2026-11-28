%% LIMO Exp. 2 — Paso 2: STUDY, diseño, primer nivel y comprobación
% Igual que el Exp. 1, con una sola variable categórica 'type' de 3 niveles (pos, neg, neu):
% un beta por condición y sujeto (+ la constante).
% Primer nivel en 0-600 ms: cubre todas las ventanas que se van a probar (la más tardía acaba
% en 510 ms). Como el modelo OLS ajusta cada punto temporal por separado, los betas en esas
% ventanas son idénticos a los de un primer nivel de 0-900 ms, y ocupa bastante menos disco.
% Al final comprueba que los betas son las medias de cada condición en el orden pos, neg, neu,
% y borra lo que el segundo nivel no usa (Yr, Yhat, Res y .daterp) para liberar espacio.

clear; clc
addpath('C:\toolbox\eeglab2022.1');
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab('nogui');

ruta_sets   = 'C:\LIMO_exotimes\Exp2\sets_bids\';
condiciones = {'pos', 'neg', 'neu'};
libre = @() java.io.File('C:\').getFreeSpace / 1e9;
assert(libre() >= 10, 'Solo hay %.1f GB libres en C: hacen falta unos 10 GB para el primer nivel', libre());

%% 1. STUDY con los 42 .set
files = dir(fullfile(ruta_sets, 'sub-*', 'eeg', 'sub-*_task-fade_eeg.set'));
fprintf('%d archivos .set\n', numel(files));
assert(numel(files) == 42, 'Deberían ser 42 .set');
cmd = cell(1, numel(files));
for i = 1:numel(files)
    suj = extractBetween(files(i).name, 'sub-', '_task'); suj = suj{1};
    cmd{i} = {'index', i, 'load', fullfile(files(i).folder, files(i).name), 'subject', ['sub-' suj]};
end
STUDY = []; ALLEEG = [];
[STUDY, ALLEEG] = std_editset(STUDY, ALLEEG, 'name', 'OP_Exp2', 'task', 'fade', ...
    'commands', cmd, 'updatedat', 'off', 'savedat', 'off', 'rmclust', 'off');
[STUDY, ALLEEG] = std_checkset(STUDY, ALLEEG);

%% 2. Diseño: una variable con las 3 condiciones, en este orden
STUDY = std_makedesign(STUDY, ALLEEG, 1, 'name', 'Emo', 'delfiles', 'off', ...
    'defaultdesign', 'off', 'variable1', 'type', 'values1', condiciones, ...
    'vartype1', 'categorical', 'subjselect', STUDY.subject);
disp('Orden de las condiciones en el diseño (= orden de los betas 1-3):')
disp(STUDY.design(1).variable(1).value)
[STUDY, ALLEEG] = pop_savestudy(STUDY, ALLEEG, 'filename', 'OP_Exp2.study', 'filepath', ruta_sets);

%% 3. Precomputar los ERP guardando los ensayos individuales
[STUDY, ALLEEG] = std_precomp(STUDY, ALLEEG, {}, 'savetrials', 'on', 'interp', 'on', ...
    'recompute', 'on', 'erp', 'on', 'erpparams', {'rmbase', [-200 0]}, ...
    'spec', 'off', 'ersp', 'off', 'itc', 'off');

%% 4. Primer nivel de LIMO (OLS, como en el Exp. 1)
STUDY = pop_limo(STUDY, ALLEEG, 'method', 'OLS', 'measure', 'daterp', ...
    'timelim', [0 600], 'erase', 'on', 'splitreg', 'off', 'interaction', 'off');
[STUDY, ALLEEG] = pop_savestudy(STUDY, ALLEEG, 'savemode', 'resave');

%% 5. Comprobación: betas = medias de cada condición, en el orden esperado
l = dir(fullfile(ruta_sets, 'derivatives', '**', 'Beta_files_*GLM*.txt'));
assert(numel(l) == 1, 'Esperaba una lista de betas y hay %d', numel(l));
lista = fullfile(l.folder, l.name);
a = strtrim(readlines(lista, 'EmptyLineRule', 'skip'));
fprintf('\nLista de betas: %s (%d sujetos)\n', lista, numel(a));
assert(numel(a) == 42, 'La lista de betas no tiene 42 sujetos');

carp = fileparts(a(1));
suj  = extractBetween(a(1), 'sub-', filesep); suj = char(suj(1));
B = load(a(1)); c = fieldnames(B); Bt = B.(c{1});
L = load(fullfile(carp, 'LIMO.mat')); L = L.LIMO;
fprintf('Sujeto %s | betas %s (canales x tiempos x [3 condiciones + constante]) | %.1f a %.1f ms, %d puntos\n', ...
    suj, mat2str(size(Bt)), L.data.start, L.data.end, numel(L.data.timevect));
EEG = pop_loadset('filename', ['sub-' suj '_task-fade_eeg.set'], 'filepath', fullfile(ruta_sets, ['sub-' suj], 'eeg'));
idx = L.data.trim1:L.data.trim2;
ev  = {EEG.event.type};
M   = zeros(size(Bt, 1), numel(idx), 3);
for k = 1:3, M(:, :, k) = mean(EEG.data(:, idx, strcmp(ev, condiciones{k})), 3); end
Bc  = Bt(:, :, 1:3);
dif = max(abs((M - mean(M, 3)) - (Bc - mean(Bc, 3))), [], 'all');
Bx  = Bc(:, :, [2 1 3]);
dx  = max(abs((M - mean(M, 3)) - (Bx - mean(Bx, 3))), [], 'all');
fprintf('Diferencia máxima betas vs medias: %.2g µV (debe ser ~0)\n', dif);
fprintf('Con pos y neg intercambiados: %.2g µV (debe ser claramente > 0)\n', dx);
assert(dif < 1e-3 && dx > 0.1, 'Los betas no corresponden a las condiciones en el orden esperado: no borro nada');

%% 6. Liberar espacio: lo que el segundo nivel no usa
[~, nomCarp] = fileparts(carp);                        % carpeta del primer nivel de cada sujeto
primer = fullfile(ruta_sets, 'derivatives', 'sub-*', 'eeg', char(nomCarp));
f = [dir(fullfile(primer, '*desc-Yhat.mat')); dir(fullfile(primer, '*desc-Res.mat')); dir(fullfile(primer, '*desc-Yr.mat'))];
g = dir(fullfile(ruta_sets, 'sub-*', 'eeg', '*.daterp'));
fprintf('\nBorro %d archivos Yr/Yhat/Res (%.1f GB) y %d .daterp (%.1f GB)\n', numel(f), sum([f.bytes]) / 1e9, ...
    numel(g), sum([g.bytes]) / 1e9);
for i = 1:numel(f), delete(fullfile(f(i).folder, f(i).name)); end
for i = 1:numel(g), delete(fullfile(g(i).folder, g(i).name)); end
fprintf('Betas: %d | LIMO.mat: %d (deben ser 42 y 42)\n', numel(dir(fullfile(primer, '*desc-Betas.mat'))), ...
    numel(dir(fullfile(primer, 'LIMO.mat'))));
fprintf('Espacio libre en C: %.1f GB\n', libre());
