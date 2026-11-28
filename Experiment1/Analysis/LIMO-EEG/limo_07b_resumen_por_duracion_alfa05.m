%% LIMO — Paso 7b: mismos contrastes por duración, reevaluados a alfa = .05
% No recalcula nada: usa los archivos y bootstraps del paso 7 y solo cambia el umbral.
% Imprime, para cada duración y contraste, los tramos con clusters y con máximo
% estadístico a .05 (y debajo, para comparar, a .05/3).

clear; clc
addpath('C:\toolbox\eeglab2022.1'); eeglab nogui

raiz  = 'C:\LIMO_exotimes\Exp1\segundo_nivel\por_duracion\';
deriv = 'C:\LIMO_exotimes\Exp1\sets_bids\derivatives\';
dur   = {'D125', 'D250', 'D500'};
vent  = [185 385; 310 510; 560 760];
betas = {[1 2 3], [4 5 6], [7 8 9]};
contr = {'neg-pos', [2 1]; 'neu-pos', [3 1]; 'neu-neg', [3 2]};
alfas = [0.05, 0.05/3];

diary(fullfile(raiz, 'resumen_por_duracion_alfa05.txt'));
for d = 1:3
    nombre = sprintf('%d-%d', vent(d,1), vent(d,2));
    lista  = fullfile(deriv, 'LIMO_OP_Exp1', ['Beta_files_OP_Exp1_EmoxDur_' nombre '.txt']);
    M = medias_betas(lista);
    fprintf('\n#################### %s (%d-%d ms) ####################\n', dur{d}, vent(d,1), vent(d,2));
    for c = 1:3
        par = betas{d}(contr{c,2});
        dif = M(:,:,par(1)) - M(:,:,par(2));
        fprintf('\n%s (t > 0: %s más positivo)\n', contr{c,1}, extractBefore(contr{c,1}, '-'));
        for a = alfas
            fprintf('  --- alfa = %.4f ---\n', a);
            resumir(fullfile(raiz, [dur{d} '_' contr{c,1}]), a, dif);
        end
    end
end
diary off
fprintf('\nResumen guardado en %s\n', fullfile(raiz, 'resumen_por_duracion_alfa05.txt'));

%% ===================== funciones (no se ejecutan por separado) =====================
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
    R = load(f(1).name); R = R.Rep_ANOVA; F = R(:,:,1);
    t = linspace(LIMO.data.start, LIMO.data.end, size(F,2));
    stat = sign(dif) .* sqrt(F);
    [Pc, mClu] = limo_stat_values(f(1).name, alfa, 2, LIMO);
    [~,  mMax] = limo_stat_values(f(1).name, alfa, 4, LIMO);
    mMax = mMax > 0;
    ids = reshape(unique(mClu(mClu > 0)), 1, []);
    if isempty(ids), fprintf('   clusters: nada\n'); end
    for c = ids
        m = mClu == c; informe(m, F, stat, t, lab, sprintf('cluster p = %.3f |', min(Pc(m))));
    end
    seg = tramos(any(mMax, 1), 2);
    if isempty(seg), fprintf('   máx. estadístico: nada\n'); end
    for s = 1:size(seg,1)
        m = false(size(mMax)); m(:, seg(s,1):seg(s,2)) = mMax(:, seg(s,1):seg(s,2));
        informe(m, F, stat, t, lab, 'máx. estadístico |');
    end
end

function informe(m, F, stat, t, lab, extra)
    [ch, tp] = find(m);
    Fc = F; Fc(~m) = NaN; [~, im] = max(Fc(:)); [cm, tm] = ind2sub(size(F), im);
    chs = lab(unique(ch)); s = stat(m);
    if all(s > 0), sg = 't > 0'; elseif all(s < 0), sg = 't < 0'; else, sg = 'signos mixtos'; end
    fprintf('   %s %4.0f-%4.0f ms | %2d canales (%s) | pico t = %5.2f en %s a %.0f ms | %s\n', ...
        extra, t(min(tp)), t(max(tp)), numel(chs), sg, stat(cm,tm), lab{cm}, t(tm), strjoin(chs(1:min(12,end)), ' '));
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
