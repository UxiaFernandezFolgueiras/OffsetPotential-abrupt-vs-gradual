function robustez_outliers(dir_exp1, dir_exp2)
% ROBUSTEZ_OUTLIERS  Robustness of the behavioral results to the RT outlier criterion
% (Reviewer comment R2.7; Miller, 2023).
%
% Usage:  robustez_outliers('C:\...\abrupt', 'C:\...\fade')
%         (folders containing the Psychtoolbox output files, Output_s*.mat, of each experiment)
%
% Reads each participant's r.Performance (row 1 = RT in s, row 2 = accuracy, row 6 = condition) and
% recomputes the per-participant means under three criteria:
%   original           : RT < 200 ms or beyond the participant's mean +/- 3 SD (all of his/her trials
%                        pooled), as in the manuscript
%   anticipations_only : RT < 200 ms
%   no_exclusion       : no RT-based exclusion
% Trials without a response have no RT and are excluded in all cases. Mean RT is computed over all
% responses (correct and incorrect); error rate = 1 - proportion of correct responses among the remaining
% trials. Means are rounded to 3 decimals, as in the export to SPSS of the original pipeline.
%
% The same tests as in the manuscript are then run:
%   Experiment 1 (conditions 1-9: positive, negative, neutral at 125, 250 and 500 ms): Friedman and
%     Wilcoxon signed-rank tests for the main effects (computed, as in the manuscript, on the data of the
%     three levels of the other factor), Friedman test across the nine conditions, and pairwise
%     comparisons at each duration.
%   Experiment 2 (conditions 1-3: positive, negative, neutral): Friedman tests.
%   Comparison between D250 of Experiment 1 and Experiment 2: Experiment x Emotion interaction in an
%     aligned rank transform (ART; Wobbrock et al., 2011) mixed ANOVA, Greenhouse-Geisser corrected.
% Friedman and Wilcoxon tests are computed as in SPSS (tie corrections; Wilcoxon: zero differences
% dropped, normal approximation, no continuity correction). No toolbox is required.
%
% Output: behavioral_robustness_results.csv (in the current folder)

criterios = {'original', 'anticipations_only', 'no_exclusion'};
emo = {'positive', 'negative', 'neutral'};
dur = {'D125', 'D250', 'D500'};
pares = [2 1; 2 3; 1 3];                     % negative vs. positive, negative vs. neutral, positive vs. neutral

exp1 = cargar(dir_exp1);
exp2 = cargar(dir_exp2);
fprintf('Experiment 1: %d participants | Experiment 2: %d participants\n', numel(exp1), numel(exp2));
resumen_exclusiones('Experiment 1', exp1);
resumen_exclusiones('Experiment 2', exp2);

tabla = {};                                  % experiment, measure, test, result under each criterion
for c = 1:numel(criterios)
    [ER1, RT1] = medias_grupo(exp1, 1:9, criterios{c});     % participants x 9
    [ER2, RT2] = medias_grupo(exp2, 1:3, criterios{c});     % participants x 3
    medidas = {'error rates', ER1, ER2; 'reaction times', RT1, RT2};
    fila = 0;
    for m = 1:2
        M1 = medidas{m, 2};
        M2 = medidas{m, 3};
        emoS = [M1(:, 1:3); M1(:, 4:6); M1(:, 7:9)];          % emotion levels, durations stacked
        durS = [M1(:, [1 4 7]); M1(:, [2 5 8]); M1(:, [3 6 9])];  % duration levels, emotions stacked
        res = {};
        res(end+1, :) = {'Experiment 1', 'Emotion', txt_friedman(emoS)};
        for k = 1:3
            res(end+1, :) = {'Experiment 1', sprintf('Emotion: %s vs. %s', emo{pares(k, 1)}, emo{pares(k, 2)}), ...
                txt_wilcoxon(emoS(:, pares(k, 1)), emoS(:, pares(k, 2)))};
        end
        res(end+1, :) = {'Experiment 1', 'Duration', txt_friedman(durS)};
        pd = [1 2; 1 3; 2 3];
        for k = 1:3
            res(end+1, :) = {'Experiment 1', sprintf('Duration: %s vs. %s', dur{pd(k, 1)}, dur{pd(k, 2)}), ...
                txt_wilcoxon(durS(:, pd(k, 1)), durS(:, pd(k, 2)))};
        end
        res(end+1, :) = {'Experiment 1', 'Emotion x Duration (9 conditions)', txt_friedman(M1)};
        for d = 1:3
            X = M1(:, (d - 1) * 3 + (1:3));
            for k = 1:3
                res(end+1, :) = {'Experiment 1', sprintf('%s: %s vs. %s', dur{d}, emo{pares(k, 1)}, emo{pares(k, 2)}), ...
                    txt_wilcoxon(X(:, pares(k, 1)), X(:, pares(k, 2)))};
            end
        end
        res(end+1, :) = {'Experiment 2', 'Emotion', txt_friedman(M2)};
        Y = [M1(:, 4:6); M2];
        g = [ones(size(M1, 1), 1); 2 * ones(size(M2, 1), 1)];
        [F, df1, df2, p] = art_interaccion(Y, g);
        res(end+1, :) = {'Comparison D250 Exp. 1 vs Exp. 2', 'Experiment x Emotion (ART)', ...
            sprintf('F(%.3f, %.3f) = %.3f, %s', df1, df2, F, fmt_p(p))};
        for r = 1:size(res, 1)
            fila = fila + 1;
            tabla(fila, [1 2 3 3 + c]) = {res{r, 1}, medidas{m, 1}, res{r, 2}, res{r, 3}};
        end
    end
end

% print and save
fprintf('\n%-34s %-15s %-36s %-34s %-34s %-34s\n', 'experiment', 'measure', 'test', criterios{:});
for f = 1:size(tabla, 1)
    fprintf('%-34s %-15s %-36s %-34s %-34s %-34s\n', tabla{f, :});
end
fid = fopen('behavioral_robustness_results.csv', 'w');
fprintf(fid, 'experiment,measure,test,%s,%s,%s\n', criterios{:});
for f = 1:size(tabla, 1)
    fprintf(fid, '"%s","%s","%s","%s","%s","%s"\n', tabla{f, :});
end
fclose(fid);
fprintf('\nSaved behavioral_robustness_results.csv\n');
end


function P = cargar(carpeta)
% Performance matrix of every Output_s*.mat file in the folder
f = dir(fullfile(carpeta, 'Output_s*.mat'));
P = cell(1, numel(f));
for i = 1:numel(f)
    s = load(fullfile(carpeta, f(i).name), 'r');
    P{i} = double(s.r.Performance);
end
end


function fuera = excluidos(rt, criterio)
% trials excluded on the basis of their RT (trials without a response, RT = NaN, are always excluded)
switch criterio
    case 'original'
        v = rt(~isnan(rt));
        m = mean(v);
        sd = std(v);
        fuera = rt < m - 3 * sd | rt > m + 3 * sd | rt < 0.2;
    case 'anticipations_only'
        fuera = rt < 0.2;
    otherwise
        fuera = false(size(rt));
end
end


function [ER, RT] = medias_grupo(P, condiciones, criterio)
% per-participant error rate and mean RT (ms) in each condition, rounded to 3 decimals
ER = zeros(numel(P), numel(condiciones));
RT = ER;
for i = 1:numel(P)
    rt = P{i}(1, :);
    ac = P{i}(2, :);
    cond = P{i}(6, :);
    fuera = excluidos(rt, criterio);
    rt(fuera) = NaN;
    ac(fuera) = NaN;
    for k = 1:numel(condiciones)
        x = rt(cond == condiciones(k));
        a = ac(cond == condiciones(k));
        x = x(~isnan(x));
        a = a(~isnan(a));
        RT(i, k) = mean(x) * 1000;
        ER(i, k) = 1 - sum(a) / numel(a);
    end
end
ER = round(ER * 1000) / 1000;
RT = round(RT * 1000) / 1000;
end


function r = rangos(x)
% average ranks, with ties sharing the mean of their ranks
x = x(:);
[xs, idx] = sort(x);
n = numel(x);
r = zeros(n, 1);
i = 1;
while i <= n
    j = i;
    while j < n && xs(j + 1) == xs(i)
        j = j + 1;
    end
    r(idx(i:j)) = (i + j) / 2;
    i = j + 1;
end
end


function t = empates(x)
% sizes of the groups of tied values
[~, ~, g] = unique(x(:));
t = accumarray(g(:), 1);
end


function s = txt_friedman(X)
% Friedman test with tie correction (X: blocks x conditions)
[n, k] = size(X);
R = zeros(n, k);
T = 0;
for i = 1:n
    R(i, :) = rangos(X(i, :))';
    t = empates(X(i, :));
    T = T + sum(t .^ 3 - t);
end
chi2 = (12 / (n * k * (k + 1)) * sum(sum(R, 1) .^ 2) - 3 * n * (k + 1)) / (1 - T / (n * (k ^ 3 - k)));
p = gammainc(chi2 / 2, (k - 1) / 2, 'upper');
s = sprintf('chi2(%d) = %.3f, %s', k - 1, chi2, fmt_p(p));
end


function s = txt_wilcoxon(a, b)
% Wilcoxon signed-rank test as in SPSS
d = round((a(:) - b(:)) * 1e9) / 1e9;        % rounding keeps true ties despite floating-point error
d = d(d ~= 0);
n = numel(d);
r = rangos(abs(d));
t = empates(abs(d));
v = n * (n + 1) * (2 * n + 1) / 24 - sum(t .^ 3 - t) / 48;
z = (sum(r(d > 0)) - n * (n + 1) / 4) / sqrt(v);
p = erfc(abs(z) / sqrt(2));
s = sprintf('Z = %.3f, %s', -abs(z), fmt_p(p));  % SPSS sign convention
end


function [F, df1, df2, p] = art_interaccion(Y, g)
% ART mixed ANOVA, 2 groups x 3 within levels: Group x Within interaction, Greenhouse-Geisser corrected
celda = [mean(Y(g == 1, :), 1); mean(Y(g == 2, :), 1)];
gm = mean(celda(:));
mA = mean(celda, 2);
mB = mean(celda, 1);
inter = celda - repmat(mA, 1, 3) - repmat(mB, 2, 1) + gm;
alin = Y - celda(g, :) + inter(g, :);
alin = round(alin * 1e9) / 1e9;               % rounding keeps true ties despite floating-point error
R = reshape(rangos(alin(:)), size(Y));
C = [1 -1 0; 1 1 -2];
C = C ./ repmat(sqrt(sum(C .^ 2, 2)), 1, 3);  % orthonormal within-subject contrasts
Z1 = R(g == 1, :) * C';
Z2 = R(g == 2, :) * C';
n1 = size(Z1, 1);
n2 = size(Z2, 1);
D1 = Z1 - repmat(mean(Z1, 1), n1, 1);
D2 = Z2 - repmat(mean(Z2, 1), n2, 1);
E = D1' * D1 + D2' * D2;
dif = mean(Z1, 1) - mean(Z2, 1);
ssh = (dif * dif') / (1 / n1 + 1 / n2);
dfe = (n1 + n2 - 2) * 2;
F = (ssh / 2) / (trace(E) / dfe);
S = E / (n1 + n2 - 2);
ep = trace(S) ^ 2 / (2 * trace(S * S));
df1 = 2 * ep;
df2 = dfe * ep;
p = betainc(df2 / (df2 + df1 * F), df2 / 2, df1 / 2);
end


function s = fmt_p(p)
if p < .001
    s = 'p < .001';
else
    s = strrep(sprintf('p = %.3f', p), '0.', '.');
end
end


function resumen_exclusiones(nombre, P)
% number and percentage of trials excluded by each criterion
total = 0; sinresp = 0; n_orig = 0; n_ant = 0; lentos = 0;
p_orig = zeros(1, numel(P));
p_ant = p_orig;
for i = 1:numel(P)
    rt = P{i}(1, :);
    v = rt(~isnan(rt));
    fo = excluidos(rt, 'original');
    fa = excluidos(rt, 'anticipations_only');
    total = total + numel(rt);
    sinresp = sinresp + sum(isnan(rt));
    n_orig = n_orig + sum(fo);
    n_ant = n_ant + sum(fa);
    lentos = lentos + sum(rt > mean(v) + 3 * std(v));
    p_orig(i) = 100 * mean(fo);
    p_ant(i) = 100 * mean(fa);
end
fprintf('\n%s: %d trials; no response: %d (%.2f%%)\n', nombre, total, sinresp, 100 * sinresp / total);
fprintf('  original criterion: %d trials (%.2f%%; per participant %.2f-%.2f%%), %d of them slower than mean + 3 SD\n', ...
    n_orig, 100 * n_orig / total, min(p_orig), max(p_orig), lentos);
fprintf('  anticipations only (< 200 ms): %d trials (%.2f%%; per participant %.2f-%.2f%%)\n', ...
    n_ant, 100 * n_ant / total, min(p_ant), max(p_ant));
end
