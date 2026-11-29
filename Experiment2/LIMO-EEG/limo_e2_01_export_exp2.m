%% LIMO Exp. 2 — Paso 1: exportar los ensayos FINALES del Exp. 2 (fade) a EEGLAB
% Origen: medsindiv.mat de cada sujeto -> .ERP.datos.finales (3 celdas: pos, neg, neu).
% % Mismo procesado que el Exp. 1: 64 canales EEG, época -200 a 900 ms y línea base de -200 a 0 ms
% (finales ya la tiene: el ajuste debe salir ~0).
% Cada época lleva un evento con type = 'pos' | 'neg' | 'neu'.
% Escribe en carpetas BIDS: C:\LIMO_exotimes\Exp2\sets_bids\sub-SXXXX\eeg\sub-SXXXX_task-fade_eeg.set

clear; clc
addpath('C:\toolbox\eeglab2022.1');
eeglab nogui

ruta_datos = 'U:\UAM\Experimentos\exotimes\exotimesFade\analisis\datos\';
ruta_out   = 'C:\LIMO_exotimes\Exp2\sets_bids\';
montaje    = fullfile(fileparts(mfilename('fullpath')), 'biosemi64.xyz');   % en la misma carpeta que este script
if ~exist(montaje, 'file'), error('No se encuentra el montaje: %s', montaje); end
if ~isempty(dir(fullfile(ruta_out, 'sub-*')))
    error('Ya hay datos en %s: bórralos antes de exportar', ruta_out);
end
if ~exist(ruta_out, 'dir'), mkdir(ruta_out); end
fprintf('Espacio libre en C: %.1f GB (para todo el Exp. 2 hacen falta unos 12 GB)\n', java.io.File('C:\').getFreeSpace / 1e9);

%% Sujetos: los 42 del artículo (no se excluyó ninguno)
sujetos = {'S11317','S21018','S31118','S41318','S51518','S61618','S71019','S81119', ...
           'S91319','S101619','S111320','S121520','S131620','S141021','S151121', ...
           'S161024','S171524','S181025','S191325','S201026','S211326','S221526', ...
           'S231027','S241227','S251327','S261527','S271727','S281028','S291128', ...
           'S301328','S311005','S321105','S331305','S341505','S351004','S361104', ...
           'S371304','S381504','S391005','S401105','S411308','S421508'};
fprintf('%d sujetos\n', numel(sujetos));

%% Parámetros
emo     = {'pos', 'neg', 'neu'};   % orden de las celdas de finales (comprobado con el GND)
ventana = [-0.2 0.9];              % s (época que se guarda; los datos llegan a 898 ms)
lb      = [-0.2 0];                % s (línea base)

resumen  = zeros(numel(sujetos), 3);
cambioLB = zeros(numel(sujetos), 1);
difMeds  = zeros(numel(sujetos), 1);
etiq0    = {};

for s = 1:numel(sujetos)
    f = fullfile(ruta_datos, sujetos{s}, 'medsindiv.mat');
    assert(isfile(f), 'Falta %s', f);
    S = load(f); v = fieldnames(S); D = S.(v{1}).ERP.datos; clear S

    epocas = {}; tipos = {};
    for k = 1:3
        dc  = D.finales{k};
        acc = 0;
        for tr = 1:numel(dc.trial)
            t   = dc.time{tr};
            idx = t >= ventana(1) - 1e-6 & t <= ventana(2) + 1e-6;
            seg = dc.trial{tr}(1:64, idx);
            tt  = t(idx);
            base = mean(seg(:, tt >= lb(1) & tt <= lb(2)), 2);
            cambioLB(s) = max(cambioLB(s), max(abs(base)));
            seg = seg - base;
            acc = acc + seg;
            epocas{end+1} = seg;       %#ok<SAGROW>
            tipos{end+1}  = emo{k};    %#ok<SAGROW>
        end
        resumen(s, k) = numel(dc.trial);
        difMeds(s) = max(difMeds(s), max(abs(acc / numel(dc.trial) - D.meds{k}.avg(1:64, idx)), [], 'all'));
    end

    % Mismos 64 canales, en el mismo orden, en todos los sujetos
    etiq = dc.label(1:64);
    if s == 1
        etiq0 = etiq;
        fprintf('Época: %.1f a %.1f ms, %d puntos\n', tt(1)*1000, tt(end)*1000, numel(tt));
        disp('Primeros canales en los datos:'); disp(etiq(1:6)');
    else
        assert(isequal(etiq, etiq0), 'Los canales de %s no coinciden con los del primer sujeto', sujetos{s});
    end
    npts = cellfun(@(x) size(x, 2), epocas);
    assert(all(npts == npts(1)), 'Las épocas de %s no tienen todas la misma longitud', sujetos{s});

    X = cat(3, epocas{:});
    EEG = pop_importdata('dataformat', 'array', 'nbchan', 64, 'data', X, ...
        'srate', 512, 'pnts', size(X, 2), 'xmin', tt(1), 'chanlocs', montaje, ...
        'subject', sujetos{s}, 'setname', [sujetos{s} '_exp2']);
    [~, i0] = min(abs(EEG.times));
    for e = 1:size(X, 3)
        EEG.event(e).type    = tipos{e};
        EEG.event(e).latency = (e - 1) * EEG.pnts + i0;
        EEG.event(e).epoch   = e;
        EEG.event(e).emotion = tipos{e};
    end
    EEG = eeg_checkset(EEG, 'eventconsistency');
    if s == 1
        disp('Primeros canales en el montaje:'); disp({EEG.chanlocs(1:6).labels});
    end

    carpeta_suj = fullfile(ruta_out, ['sub-' sujetos{s}], 'eeg');
    if ~exist(carpeta_suj, 'dir'), mkdir(carpeta_suj); end
    pop_saveset(EEG, 'filename', ['sub-' sujetos{s} '_task-fade_eeg.set'], 'filepath', carpeta_suj);
    fprintf('%s: %d ensayos | ajuste de línea base %.2g µV | dif. con meds %.2g µV\n', ...
        sujetos{s}, size(X, 3), cambioLB(s), difMeds(s));
end

%% Resumen
T = array2table(resumen, 'RowNames', sujetos, 'VariableNames', emo);
disp(T)
fprintf('Media de ensayos por condición: %s | mínimo: %s\n', mat2str(round(mean(resumen), 2)), mat2str(min(resumen)));
fprintf('(compárala con lo que dice el artículo para el Exp. 2)\n');
fprintf('Mayor ajuste de línea base: %.2g µV | mayor diferencia con meds: %.2g µV (las dos ~0)\n', ...
    max(cambioLB), max(difMeds));
writetable(T, fullfile(ruta_out, 'ensayos_por_condicion.csv'), 'WriteRowNames', true);
fprintf('%d .set guardados en %s\n', numel(dir(fullfile(ruta_out, 'sub-*', 'eeg', '*.set'))), ruta_out);
fprintf('Espacio libre en C: %.1f GB\n', java.io.File('C:\').getFreeSpace / 1e9);
assert(max(cambioLB) < 1e-6 && max(difMeds) < 1e-6, ...
    'Lo exportado no coincide con meds: revisa antes de seguir con el paso 2');
