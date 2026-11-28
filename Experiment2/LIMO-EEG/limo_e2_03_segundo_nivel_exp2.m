%% LIMO Exp. 2 — Paso 3: emoción en varias ventanas (segundo nivel)
% Para cada ventana:
%   a) ANOVA de medidas repetidas de un factor: emoción (pos, neg, neu), p < .05
%   b) los 3 contrastes pareados (neg-pos, neu-pos, neu-neg), cada uno como ANOVA de medidas
%      repetidas de 2 niveles (medias, como en el Exp. 1), a p < .05 y a p < .05/3
% Correcciones: clusters y máximo estadístico; 1000 bootstraps.
% Ventanas:
%   310-510 ms  ventana del OP de D250 fijada de antemano (la misma que en el Exp. 1): la principal
%   413-430 ms  la del artículo (efecto de D250 del Exp. 1 con tmax)
%   416-510 ms  la de la comparación entre experimentos (tramos tardíos de D250 neu-pos con LIMO)
% No repite el primer nivel: usa copias de los betas recortadas a cada ventana (idénticas a reajustar).
% Para repetir solo el resumen: ejecuta la sección 0 y después la 2 (Run Section).

%% 0. Parámetros
clear; clc
addpath('C:\toolbox\eeglab2022.1'); eeglab nogui

deriv    = 'C:\LIMO_exotimes\Exp2\sets_bids\derivatives\';
l = dir(fullfile(deriv, '**', 'Beta_files_*GLM*.txt'));
assert(numel(l) == 1, 'Esperaba una lista de betas del primer nivel y hay %d', numel(l));
lista0   = fullfile(l.folder, l.name);
chanlocs = fullfile(deriv, 'limo_gp_level_chanlocs.mat');
raiz     = 'C:\LIMO_exotimes\Exp2\segundo_nivel\';
nboot    = 1000;

vent    = [310 510; 413 430; 416 510];
nomVent = {'OP de D250, fijada de antemano', 'ventana del artículo', 'región de la comparación entre experimentos'};
contr   = {'neg-pos', [2 1]; 'neu-pos', [3 1]; 'neu-neg', [3 2]};    % betas 1 pos, 2 neg, 3 neu

%% 1. Análisis (12 ANOVAs con 1000 bootstraps cada una)
assert(isfile(chanlocs), 'No encuentro %s', chanlocs);
if exist(raiz, 'dir'), error('La carpeta %s ya existe: bórrala antes de volver a lanzar', raiz); end
mkdir(raiz)
tic
for v = 1:size(vent, 1)
    nombre = sprintf('%d-%d', vent(v,1), vent(v,2));
    lista  = recortar_betas(lista0, vent(v,:), nombre);
    lanzar_rm(fullfile(raiz, [nombre '_emocion']), chanlocs, lista, {[1 2 3]}, nboot);
    for c = 1:3
        lanzar_rm(fullfile(raiz, [nombre '_' contr{c,1}]), chanlocs, lista, {contr{c,2}}, nboot);
    end
    fprintf('\n>>> %s terminado (%.0f min en total)\n', nombre, toc/60);
end

%% 2. Resumen
diary(fullfile(raiz, 'resumen_exp2.txt'));
for v = 1:size(vent, 1)
    nombre = sprintf('%d-%d', vent(v,1), vent(v,2));
    lista  = fullfile(fileparts(lista0), ['Beta_files_OP_Exp2_Emo_' nombre '.txt']);
    M = medias_betas(lista);
    fprintf('\n#################### %s ms (%s) ####################\n', nombre, nomVent{v});
    fprintf('\nANOVA de emoción (p < .05):\n');
    resumir(fullfile(raiz, [nombre '_emocion']), 0.05, []);
    for c = 1:3
        par = contr{c,2};
        dif = M(:,:,par(1)) - M(:,:,par(2));
        fprintf('\n%s (t > 0: %s más positivo)\n', contr{c,1}, extractBefore(contr{c,1}, '-'));
        for alfa = [0.05, 0.05/3]
            fprintf('  --- alfa = %.4f ---\n', alfa);
            resumir(fullfile(raiz, [nombre '_' contr{c,1}]), alfa, dif);
        end
    end
end
diary off
fprintf('\nResumen guardado en %s\n', fullfile(raiz, 'resumen_exp2.txt'));


%% ===================== funciones (no se ejecutan por separado) =====================
function lista = recortar_betas(lista0, ventana, nombre)
% Copias de los betas del primer nivel recortadas a la ventana (los originales no se tocan)
    archivos = strtrim(readlines(lista0, 'EmptyLineRule', 'skip'));
    nuevas   = strings(numel(archivos), 1);
    for s = 1:numel(archivos)
        [carp, nom, ext] = fileparts(archivos(s));
        B = load(archivos(s)); campo = fieldnames(B); Betas = B.(campo{1});
        L = load(fullfile(carp, 'LIMO.mat'));       LIMO = L.LIMO;
        tv  = LIMO.data.timevect;
        assert(size(Betas, 2) == numel(tv), 'Betas y vector de tiempos no coinciden en %s', nom);
        idx = find(tv >= ventana(1) & tv <= ventana(2));
        assert(~isempty(idx), 'La ventana %s queda fuera del primer nivel', nombre);
        Betas = Betas(:, idx, :);
        t1 = LIMO.data.trim1;
        LIMO.data.trim1    = t1 + idx(1) - 1;
        LIMO.data.trim2    = t1 + idx(end) - 1;
        LIMO.data.start    = tv(idx(1));
        LIMO.data.end      = tv(idx(end));
        LIMO.data.timevect = tv(idx);
        [padre, ~] = fileparts(carp);
        nuevaCarp = fullfile(padre, ['OP_Exp2_Emo_' nombre]);
        assert(~strcmp(nuevaCarp, carp), 'No reconozco la carpeta %s: no escribo nada', carp);
        if ~exist(nuevaCarp, 'dir'), mkdir(nuevaCarp); end
        LIMO.dir = char(nuevaCarp);
        save(fullfile(nuevaCarp, nom + ext), 'Betas');
        save(fullfile(nuevaCarp, 'LIMO.mat'), 'LIMO');
        nuevas(s) = fullfile(nuevaCarp, nom + ext);
    end
    lista = fullfile(fileparts(lista0), ['Beta_files_OP_Exp2_Emo_' nombre '.txt']);
    writelines(nuevas, lista);
    fprintf('\n%s: %d sujetos | %.1f-%.1f ms | %d puntos\n', nombre, numel(nuevas), ...
        LIMO.data.start, LIMO.data.end, numel(idx));
end

function lanzar_rm(salida, chanlocs, lista, par, nboot)
    mkdir(salida); cd(salida)
    limo_random_select('Repeated Measures ANOVA', chanlocs, ...
        'LIMOfiles', {char(lista)}, 'analysis_type', 'Full scalp analysis', ...
        'parameters', par, 'factor names', {'emotion'}, 'type', 'Channels', ...
        'nboot', nboot, 'tfce', 0, 'skip design check', 'yes');
end

function M = medias_betas(lista)
    a = strtrim(readlines(lista, 'EmptyLineRule', 'skip'));
    for s = 1:numel(a)
        B = load(a(s)); c = fieldnames(B); X = B.(c{1});
        if s == 1, M = zeros(size(X)); end
        M = M + X / numel(a);
    end
end

function resumir(carpeta, alfa, dif)
    cd(carpeta)
    L = load('LIMO.mat'); LIMO = L.LIMO;
    lab = {LIMO.data.chanlocs.labels};
    f = dir('Rep_ANOVA_Main_effect*.mat');
    R = load(f(1).name); R = R.Rep_ANOVA; F = R(:,:,1); p = R(:,:,2);
    t = linspace(LIMO.data.start, LIMO.data.end, size(F,2));
    if isempty(dif), stat = F; nomStat = 'F'; else, stat = sign(dif) .* sqrt(F); nomStat = 't'; end
    [Pc, mClu] = limo_stat_values(f(1).name, alfa, 2, LIMO);     % clusters
    [~,  mMax] = limo_stat_values(f(1).name, alfa, 4, LIMO);     % máximo estadístico
    mMax = mMax > 0;
    ids = reshape(unique(mClu(mClu > 0)), 1, []);
    if isempty(ids), fprintf('   clusters: nada\n'); end
    for c = ids
        m = mClu == c;
        informe(m, F, stat, t, lab, nomStat, sprintf('cluster p = %.3f |', min(Pc(m))));
    end
    seg = tramos(any(mMax, 1), 2);
    if isempty(seg), fprintf('   máx. estadístico: nada\n'); end
    for s = 1:size(seg,1)
        m = false(size(mMax)); m(:, seg(s,1):seg(s,2)) = mMax(:, seg(s,1):seg(s,2));
        informe(m, F, stat, t, lab, nomStat, 'máx. estadístico |');
    end
    [Fm, im] = max(F(:)); [cm, tm] = ind2sub(size(F), im);
    fprintf('   F máx. en la ventana: %.1f (%s, %.0f ms; p sin corregir = %.4f)\n', Fm, lab{cm}, t(tm), p(im));
end

function informe(m, F, stat, t, lab, nomStat, extra)
    [ch, tp] = find(m);
    Fc = F; Fc(~m) = NaN; [~, im] = max(Fc(:)); [cm, tm] = ind2sub(size(F), im);
    chs = lab(unique(ch));
    s = stat(m);
    if strcmp(nomStat, 't')
        if all(s > 0), sg = ' (t > 0)'; elseif all(s < 0), sg = ' (t < 0)'; else, sg = ' (signos mixtos)'; end
    else
        sg = '';
    end
    fprintf('   %s %4.0f-%4.0f ms | %2d canales%s | pico %s = %6.2f en %-4s a %4.0f ms | %s\n', ...
        extra, t(min(tp)), t(max(tp)), numel(chs), sg, nomStat, stat(cm,tm), lab{cm}, t(tm), ...
        strjoin(chs(1:min(12, end)), ' '));
end

function seg = tramos(v, gap)
    v = v(:)'; seg = zeros(0, 2);
    if ~any(v), return; end
    d = diff([0 v 0]); ini = find(d == 1); fin = find(d == -1) - 1;
    seg = [ini(1) fin(1)];
    for i = 2:numel(ini)
        if ini(i) - seg(end, 2) - 1 <= gap, seg(end, 2) = fin(i);
        else, seg(end+1, :) = [ini(i) fin(i)]; end %#ok<AGROW>
    end
end
