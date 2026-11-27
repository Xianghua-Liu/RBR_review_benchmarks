function postprocess_arch_benchmark(res_dir, suffix)
%POSTPROCESS_ARCH_BENCHMARK Tables for the arch runs (summary and Fig. 8 check).
%
% Reads results/summary<suffix>.csv and the per-run .mat files and writes
%   results/review_tables<suffix>.md      summary table plus the lettered-limit check
%   results/fig8_comparison<suffix>.csv   computed vs printed limit loads of Fig. 8
%                                         (asymmetric case, E1 runs)
%   results/fig7_comparison<suffix>.csv   computed vs printed limit loads of Fig. 7
%                                         (symmetric case, E5 runs), when present
% Read only with respect to the runs; no analysis is repeated.
%
% The lettered values of Figs. 7 and 8 are matched to the computed turning points
% by value and sign, in path order, not by list index: the computed path contains
% additional small load undulations between the lettered extrema, so a purely
% positional comparison would misalign the letters. A letter is reported as
% unmatched when the closest admissible turning point differs from the printed
% value by more than 15%. The same rule is applied to both figures.

if nargin < 1 || isempty(res_dir)
    res_dir = fullfile(fileparts(mfilename('fullpath')), 'results');
end
if nargin < 2 || isempty(suffix), suffix = ''; end

lines = {};
lines{end+1} = '# Arch GDC runs';

summary_file = fullfile(res_dir, sprintf('summary%s.csv', suffix));
if exist(summary_file, 'file')
    T = readtable(summary_file, 'Delimiter', ',');
    lines{end+1} = '';
    lines{end+1} = sprintf('## summary%s.csv', suffix);
    lines{end+1} = '';
    lines{end+1} = md_table(T);
end

% ---- lettered limit loads of Fig. 8 (asymmetric case) --------------------
if ~strcmp(suffix, '_sym')
    runs = dir(fullfile(res_dir, 'E1_E2000_RBR_Ne*_lam*.mat'));
    [rows, ref] = letter_rows(res_dir, runs, 'fig8_asym');
    if ~isempty(rows)
        writetable(struct2table(rows), ...
            fullfile(res_dir, sprintf('fig8_comparison%s.csv', suffix)));
        lines = [lines, letter_section(rows, ref, ...
            'Computed vs printed limit loads, Fig. 8 (asymmetric case)', suffix)];
    end
end

% ---- lettered limit loads of Fig. 7 (symmetric case, E5 runs) ------------
runs7 = dir(fullfile(res_dir, 'E5_*.mat'));
if ~isempty(runs7)
    [rows7, ref7] = letter_rows(res_dir, runs7, 'fig7_sym');
    if ~isempty(rows7)
        writetable(struct2table(rows7), ...
            fullfile(res_dir, sprintf('fig7_comparison%s.csv', suffix)));
        lines = [lines, letter_section(rows7, ref7, ...
            'Computed vs printed limit loads, Fig. 7 (symmetric case)', suffix)];
    end
end

fid = fopen(fullfile(res_dir, sprintf('review_tables%s.md', suffix)), 'w');
for i = 1:numel(lines)
    fprintf(fid, '%s\n', lines{i});
end
fclose(fid);
fprintf('postprocess: %s\n', fullfile(res_dir, sprintf('review_tables%s.md', suffix)));
end

function [rows, ref] = letter_rows(res_dir, runs, case_name)
%LETTER_ROWS Greedy same-sign, in-path-order, closest-value matching of the
% lettered limit loads of the given figure to the computed turning points.
rows = struct('run', {}, 'letter', {}, 'P_ref', {}, 'P_computed', {}, ...
              'rel_diff', {}, 'v_computed', {}, 'matched_step', {});
ref = arch_reference_labels(case_name);
if isempty(runs), return; end
[~, isort] = sort({runs.name});
runs = runs(isort);
for k = 1:numel(runs)
    S = load(fullfile(res_dir, runs(k).name));
    lt = S.R.extrema.load_turning;          % [step, v, P]
    used = false(size(lt, 1), 1);
    prev = 0;
    for j = 1:numel(ref.P)
        target = ref.P(j);
        best = 0; bestd = Inf;
        for i = 1:size(lt, 1)
            if used(i) || i <= prev, continue; end
            if sign(lt(i, 3)) ~= sign(target), continue; end
            d = abs(lt(i, 3) - target) / max(abs(target), realmin);
            if d < bestd
                bestd = d; best = i;
            end
        end
        r = struct('run', runs(k).name, 'letter', ref.letters{j}, ...
            'P_ref', target, 'P_computed', NaN, 'rel_diff', NaN, ...
            'v_computed', NaN, 'matched_step', NaN);
        if best > 0 && bestd <= 0.15
            used(best) = true;
            prev = best;
            r.P_computed = lt(best, 3);
            r.rel_diff   = (lt(best, 3) - target) / abs(target);
            r.v_computed = lt(best, 2);
            r.matched_step = lt(best, 1);
        end
        rows(end+1) = r; %#ok<AGROW>
    end
end
end

function out = letter_section(rows, ref, heading, suffix)
out = {};
out{end+1} = '';
out{end+1} = ['## ' heading];
out{end+1} = '';
out{end+1} = ['Reference values: ' ref.source ' (' ref.figure ...
    '), read from the printed figure.'];
out{end+1} = '';
out{end+1} = ['Matching: closest turning point of the same sign after the ' ...
    'previous match, tolerance 15 per cent. A blank row is unmatched. ' ...
    'The computed path contains small load undulations in addition to ' ...
    'the lettered extrema; the raw lists are in summary' suffix '.csv ' ...
    '(load_turning_P) and in the per-run .mat files.'];
out{end+1} = '';
out{end+1} = md_table(struct2table(rows));
end

function s = md_table(T)
names = T.Properties.VariableNames;
s = ['| ' strjoin(names, ' | ') ' |'];
s = [s sprintf('\n') '|' repmat('---|', 1, numel(names))];
for i = 1:height(T)
    cells = cell(1, numel(names));
    for j = 1:numel(names)
        C = T.(names{j});
        if iscell(C)
            v = C{i};
        elseif ischar(C) && size(C, 1) > 1
            v = C(i, :);
        elseif ischar(C)
            v = C;
        else
            v = C(i);
        end
        if ischar(v)
            cells{j} = strtrim(v);
        elseif isnumeric(v)
            if isnan(v)
                cells{j} = '';
            elseif abs(v) >= 1e4 || (abs(v) < 1e-3 && v ~= 0)
                cells{j} = sprintf('%.3e', v);
            else
                cells{j} = sprintf('%.4g', v);
            end
        else
            cells{j} = char(string(v));
        end
    end
    s = [s sprintf('\n') '| ' strjoin(cells, ' | ') ' |']; %#ok<AGROW>
end
end
