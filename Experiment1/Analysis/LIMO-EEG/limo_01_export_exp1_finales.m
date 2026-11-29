%% LIMO — Paso 1: exportar los ensayos FINALES del Exp. 1 (FieldTrip) a EEGLAB
% Origen: medsindivCorta / medsindivMedia / medsindivLarga.mat de cada sujeto
%         -> .ERP.datos.finales (3 celdas: pos, neg, neu)
%
% Crea un .set por participante con TODOS sus ensayos (no promedios), ya en carpetas
% BIDS (sub-S26\eeg\sub-S26_task-cdtd_eeg.set)
% Cada época lleva un evento con:
%   type    = 'pos_125', 'neg_125', ... (9 condiciones)
%   emotion = 'pos' | 'neg' | 'neu'
%   stimdur = '125' | '250' | '500'
% Después: limo_02 en adelante, sin cambios.

clear; clc

%% >>> RUTAS <<<
addpath('C:\toolbox\eeglab2022.1');
eeglab nogui

ruta_datos = 'U:\UAM\Experimentos\exotimes\exotimesEmo\análisis\datos\';   % carpetas S26 ... S70
ruta_out   = 'C:\LIMO_exotimes\Exp1\sets_bids\';
montaje    = fullfile(fileparts(mfilename('fullpath')), 'biosemi64.xyz');   % en la misma carpeta que este script
if ~exist(montaje, 'file'), error('No se encuentra el montaje: %s', montaje); end
if ~isempty(dir(fullfile(ruta_out, 'sub-*')))
    error('Ya hay datos en %s: bórralos antes de exportar', ruta_out);
end
if ~exist(ruta_out, 'dir'), mkdir(ruta_out); end

%% >>> SUJETOS: los 44 del paper <<<
d = dir(fullfile(ruta_datos, 'S*'));
sujetos = {d([d.isdir]).name};
excluir = {'S27'};       % sujeto excluido en el paper
sujetos = setdiff(sujetos, excluir, 'stable');
fprintf('%d sujetos\n', numel(sujetos));

%% Parámetros
archivos = {'medsindivCorta.mat', 'medsindivMedia.mat', 'medsindivLarga.mat'};
durac    = {'125', '250', '500'};
emo      = {'pos', 'neg', 'neu'};   % orden de las celdas de finales (comprobado con los GND)
ventana  = [-0.2 1.0];              % s (época que se guarda)
lb       = [-0.2 0];                % s (línea base; finales ya la tiene: el cambio debe ser ~0)

resumen  = zeros(numel(sujetos), 9);   % nº de ensayos por condición
cambioLB = zeros(numel(sujetos), 1);   % mayor ajuste de línea base aplicado (debe ser ~0)
difMeds  = zeros(numel(sujetos), 1);   % media de lo exportado frente a meds (debe ser ~0)

for s = 1:numel(sujetos)
    epocas = {}; tipos = {}; emos = {}; durs = {};
    for a = 1:3
        f = fullfile(ruta_datos, sujetos{s}, archivos{a});
        assert(isfile(f), 'Falta %s', f);
        S = load(f); v = fieldnames(S); D = S.(v{1}).ERP.datos; clear S
        for k = 1:3
            dc  = D.finales{k};
            acc = 0;
            for tr = 1:numel(dc.trial)
                t   = dc.time{tr};
                idx = t >= ventana(1) - 1e-6 & t <= ventana(2) + 1e-6;
                seg = dc.trial{tr}(1:64, idx);                 % solo los 64 canales EEG
                tt  = t(idx);
                base = mean(seg(:, tt >= lb(1) & tt <= lb(2)), 2);
                cambioLB(s) = max(cambioLB(s), max(abs(base)));
                seg = seg - base;
                acc = acc + seg;
                epocas{end+1} = seg;                           %#ok<SAGROW>
                tipos{end+1}  = sprintf('%s_%s', emo{k}, durac{a}); %#ok<SAGROW>
                emos{end+1}   = emo{k};                        %#ok<SAGROW>
                durs{end+1}   = durac{a};                      %#ok<SAGROW>
            end
            resumen(s, 3*(a-1) + k) = numel(dc.trial);
            difMeds(s) = max(difMeds(s), max(abs(acc / numel(dc.trial) - D.meds{k}.avg(1:64, idx)), [], 'all'));
        end
        clear D
    end

    % Comprobaciones (solo con el primer sujeto se imprime el detalle)
    npts = cellfun(@(x) size(x, 2), epocas);
    assert(all(npts == npts(1)), 'Las épocas no tienen todas la misma longitud');
    if s == 1
        fprintf('Época: %.1f a %.1f ms, %d puntos\n', tt(1)*1000, tt(end)*1000, numel(tt));
        disp('Primeros canales en los datos:'); disp(dc.label(1:6)');
    end

    X = cat(3, epocas{:});     % canales x tiempo x ensayos
    EEG = pop_importdata('dataformat', 'array', 'nbchan', 64, 'data', X, ...
        'srate', 512, 'pnts', size(X, 2), 'xmin', tt(1), 'chanlocs', montaje, ...
        'subject', sujetos{s}, 'setname', [sujetos{s} '_exp1']);

    [~, i0] = min(abs(EEG.times));   % muestra del t = 0
    for e = 1:size(X, 3)
        EEG.event(e).type    = tipos{e};
        EEG.event(e).latency = (e - 1) * EEG.pnts + i0;
        EEG.event(e).epoch   = e;
        EEG.event(e).emotion = emos{e};
        EEG.event(e).stimdur = durs{e};
    end
    EEG = eeg_checkset(EEG, 'eventconsistency');

    if s == 1   % el orden de canales del .xyz debe coincidir con el de los datos
        disp('Primeros canales en el montaje:'); disp({EEG.chanlocs(1:6).labels});
    end

    carpeta_suj = fullfile(ruta_out, ['sub-' sujetos{s}], 'eeg');
    if ~exist(carpeta_suj, 'dir'), mkdir(carpeta_suj); end
    pop_saveset(EEG, 'filename', ['sub-' sujetos{s} '_task-cdtd_eeg.set'], 'filepath', carpeta_suj);
    fprintf('%s: %d ensayos | ajuste de línea base %.2g µV | dif. con meds %.2g µV\n', ...
        sujetos{s}, size(X, 3), cambioLB(s), difMeds(s));
end

%% Resumen
cond = strcat(repmat(emo, 1, 3), '_', repelem(durac, 3));
T = array2table(resumen, 'RowNames', sujetos, 'VariableNames', cond);
disp(T)
fprintf('Media de ensayos por condición: %s\n', mat2str(round(mean(resumen), 2)));
fprintf('(compárala con la Tabla 2 del artículo)\n');
fprintf('Mayor ajuste de línea base: %.2g µV | mayor diferencia con meds: %.2g µV (las dos ~0)\n', ...
    max(cambioLB), max(difMeds));
writetable(T, fullfile(ruta_out, 'ensayos_por_condicion.csv'), 'WriteRowNames', true);
fprintf('%d .set guardados en %s\n', numel(dir(fullfile(ruta_out, 'sub-*', 'eeg', '*.set'))), ruta_out);
fprintf('Espacio libre en C: %.1f GB\n', java.io.File('C:\').getFreeSpace / 1e9);
