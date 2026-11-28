%% LIMO — Paso 7: emoción dentro de cada duración, en su ventana del OP (Exp. 1)
% Para cada duración (D125 185-385, D250 310-510, D500 560-760 ms):
%   a) ANOVA de medidas repetidas de un factor: emoción (pos, neg, neu)
%   b) los 3 contrastes pareados (neg-pos, neu-pos, neu-neg), cada uno como ANOVA de
%      medidas repetidas de 2 niveles. Así se usan medias, igual que en el ómnibus y en
%      el paper (F = t^2 de una t pareada); el signo sale de la diferencia de medias.
%      Los "paired t-test" de LIMO usan siempre medias recortadas al 20% (Yuen).
% Corrección: ANOVA a p < .05; contrastes a p < .05/3 (Bonferroni, como pide R1.2),
% con clusters y con máximo estadístico.
% Para repetir solo el resumen: ejecuta la sección 0 y después la 2 (Run Section).

%% 0. Parámetros
clear; clc
addpath('C:\toolbox\eeglab2022.1'); eeglab nogui

deriv    = 'C:\LIMO_exotimes\Exp1\sets_bids\derivatives\';
lista0   = fullfile(deriv, 'LIMO_OP_Exp1', 'Beta_files_OP_Exp1_EmoxDur_GLM_Channels_Time_OLS.txt');
chanlocs = fullfile(deriv, 'limo_gp_level_chanlocs.mat');
raiz     = 'C:\LIMO_exotimes\Exp1\segundo_nivel\por_duracion\';
nboot    = 1000;

dur   = {'D125', 'D250', 'D500'};
vent  = [185 385; 310 510; 560 760];
betas = {[1 2 3], [4 5 6], [7 8 9]};                               % pos, neg, neu de cada duración
contr = {'neg-pos', [2 1]; 'neu-pos', [3 1]; 'neu-neg', [3 2]};     % posiciones dentro de [pos neg neu]

%% 1. Análisis (12 ANOVAs con 1000 bootstraps cada uno)
if exist(raiz, 'dir'), error('La carpeta %s ya existe: bórrala antes de volver a lanzar', raiz); end
mkdir(raiz)
tic
for d = 1:3
    nombre = sprintf('%d-%d', vent(d,1), vent(d,2));
    lista  = recortar_betas(lista0, vent(d,:), nombre, deriv);
    lanzar_rm(fullfile(raiz, [dur{d} '_emocion']), chanlocs, lista, {betas{d}}, nboot);
    for c = 1:3
        lanzar_rm(fullfile(raiz, [dur{d} '_' contr{c,1}]), chanlocs, lista, {betas{d}(contr{c,2})}, nboot);
    end
    fprintf('\n>>> %s terminado (%.0f min en total)\n', dur{d}, toc/60);
end

%% 2. Resumen
diary(fullfile(raiz, 'resumen_por_duracion.txt'));
for d = 1:3
    nombre = sprintf('%d-%d', vent(d,1), vent(d,2));
    lista  = fullfile(deriv, 'LIMO_OP_Exp1', ['Beta_files_OP_Exp1_EmoxDur_' nombre '.txt']);
    M = medias_betas(lista);                                     % media de los 44 sujetos
    fprintf('\n#################### %s (%d-%d ms) ####################\n', dur{d}, vent(d,1), vent(d,2));
    fprintf('ANOVA de emoción (p < .05):\n');
    resumir(fullfile(raiz, [dur{d} '_emocion']), 0.05, []);
    for c = 1:3
        par = betas{d}(contr{c,2});
        dif = M(:,:,par(1)) - M(:,:,par(2));                    % p. ej. neu - pos
        fprintf('\n%s (p < .05/3; t > 0: %s más positivo):\n', contr{c,1}, extractBefore(contr{c,1}, '-'));
        resumir(fullfile(raiz, [dur{d} '_' contr{c,1}]), 0.05/3, dif);
    end
end
diary off
fprintf('\nResumen guardado en %s\n', fullfile(raiz, 'resumen_por_duracion.txt'));


%% ===================== funciones (no se ejecutan por separado) =====================
function lista = recortar_betas(lista0, ventana, nombre, deriv)
% Copias de los betas de 0-1000 ms recortadas a la ventana (los originales no se tocan)
    archivos = strtrim(readlines(lista0, 'EmptyLineRule', 'skip'));
    nuevas   = strings(numel(archivos), 1);
    for s = 1:numel(archivos)
        [carp, nom, ext] = fileparts(archivos(s));
        B = load(archivos(s)); campo = fieldnames(B); Betas = B.(campo{1});
        L = load(fullfile(carp, 'LIMO.mat'));       LIMO = L.LIMO;
        tv  = LIMO.data.timevect;
        assert(size(Betas, 2) == numel(tv), 'Betas y vector de tiempos no coinciden en %s', nom);
        idx = find(tv >= ventana(1) & tv <= ventana(2));
        Betas = Betas(:, idx, :);
        t1 = LIMO.data.trim1;
        LIMO.data.trim1    = t1 + idx(1) - 1;
        LIMO.data.trim2    = t1 + idx(end) - 1;
        LIMO.data.start    = tv(idx(1));
        LIMO.data.end      = tv(idx(end));
        LIMO.data.timevect = tv(idx);
        nuevaCarp = strrep(carp, 'OP_Exp1_EmoxDur_GLM_Channels_Time_OLS', ['OP_Exp1_EmoxDur_' nombre]);
        assert(~strcmp(nuevaCarp, carp), 'No reconozco la carpeta %s: no escribo nada', carp);
        if ~exist(nuevaCarp, 'dir'), mkdir(nuevaCarp); end
        LIMO.dir = char(nuevaCarp);
        save(fullfile(nuevaCarp, nom + ext), 'Betas');
        save(fullfile(nuevaCarp, 'LIMO.mat'), 'LIMO');
        nuevas(s) = fullfile(nuevaCarp, nom + ext);
    end
    lista = fullfile(deriv, 'LIMO_OP_Exp1', ['Beta_files_OP_Exp1_EmoxDur_' nombre '.txt']);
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
    fprintf('   Clusters: %d\n', numel(ids));
    for c = ids
        m = mClu == c;
        informe(m, F, stat, t, lab, nomStat, sprintf('p = %.3f |', min(Pc(m))));
    end
    seg = tramos(any(mMax, 1), 2);
    fprintf('   Máximo estadístico: %d tramo(s)\n', size(seg,1));
    for s = 1:size(seg,1)
        m = false(size(mMax)); m(:, seg(s,1):seg(s,2)) = mMax(:, seg(s,1):seg(s,2));
        informe(m, F, stat, t, lab, nomStat, '');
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
    fprintf('     %s %4.0f-%4.0f ms | %2d canales%s | pico %s = %6.2f en %-4s a %4.0f ms | %s\n', ...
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
