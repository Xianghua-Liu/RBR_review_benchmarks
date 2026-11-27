function L = arch_reference_labels(case_name)
%ARCH_REFERENCE_LABELS Lettered limit loads of Yang & Shieh (1990), p. 2115.
%
% The values are read from the printed figures. They are used only to report
% the deviation of the computed paths; no value is assumed in the analysis.

switch lower(case_name)
    case 'fig8_asym'
        L.letters = {'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I'};
        L.P = [5.817, -8.562, 16.126, -22.312, 38.316, -51.992, ...
               62.552, -84.629, 105.949];
        L.figure = 'Fig. 8, asymmetric loading';
    case 'fig7_sym'
        L.letters = {'B', 'C', 'D', 'E', 'F', 'G'};
        L.P = [8.156, -22.939, 47.551, -82.162, 130.648, -182.743];
        L.figure = 'Fig. 7, symmetric loading';
    otherwise
        error('arch_reference_labels:unknown', 'unknown case "%s"', case_name);
end
L.source = 'Yang YB, Shieh MS (1990), AIAA J 28(12):2110-2116, p. 2115';
end
