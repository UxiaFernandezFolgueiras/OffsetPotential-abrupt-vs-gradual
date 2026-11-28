function limo_e2_correr(desde)
%% Ejecuta seguidos los pasos del Exp. 2 con LIMO: exportar, primer nivel y segundo nivel.
% Los tres scripts tienen que estar en la carpeta actual.
% Uso:
%   limo_e2_correr       -> desde el paso 1
%   limo_e2_correr(2)    -> desde el paso 2 (si la exportación ya está hecha), o (3)

    pasos   = {'limo_e2_01_export_exp2', 'limo_e2_02_primer_nivel_exp2', 'limo_e2_03_segundo_nivel_exp2'};
    minimos = [12, 10, 3];                       % GB libres necesarios antes de cada paso
    if nargin < 1, desde = 1; end

    carpetaScripts = pwd;
    for i = desde:numel(pasos)
        assert(exist(fullfile(carpetaScripts, [pasos{i} '.m']), 'file') == 2, ...
            'No encuentro %s.m en la carpeta actual', pasos{i});
    end
    if ~exist('C:\LIMO_exotimes\Exp2', 'dir'), mkdir('C:\LIMO_exotimes\Exp2'); end
    registro = 'C:\LIMO_exotimes\Exp2\registro_exp2.txt';
    libre = @() java.io.File('C:\').getFreeSpace / 1e9;

    t0 = tic;
    for i = desde:numel(pasos)
        diary(registro);
        fprintf('\n\n########## %s | empieza %s | libre en C: %.1f GB ##########\n', pasos{i}, datestr(now, 'HH:MM'), libre());
        if libre() < minimos(i)
            fprintf('!!!!! Hacen falta %d GB libres en C: para %s. Libera espacio y relanza desde aquí: limo_e2_correr(%d)\n', ...
                minimos(i), pasos{i}, i);
            diary off; return
        end
        cd(carpetaScripts);
        try
            ejecutar(pasos{i});
        catch err
            diary(registro);
            fprintf('\n!!!!! FALLO en %s: %s\n', pasos{i}, err.message);
            for k = 1:min(numel(err.stack), 5)
                fprintf('   en %s (línea %d)\n', err.stack(k).name, err.stack(k).line);
            end
            fprintf('Libre en C: %.1f GB. Se para aquí; los pasos anteriores están completos.\n', libre());
            diary off
            return
        end
        diary(registro);
        fprintf('\n########## %s terminado | %.0f min acumulados | libre en C: %.1f GB ##########\n', ...
            pasos{i}, toc(t0) / 60, libre());
        close all
    end
    fprintf('\nTODO TERMINADO en %.0f min. Resumen en C:\\LIMO_exotimes\\Exp2\\segundo_nivel\\resumen_exp2.txt\n', toc(t0) / 60);
    diary off
end

function ejecutar(script)
    run(script);
end
