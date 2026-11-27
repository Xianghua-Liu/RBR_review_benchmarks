function run_arch(res_dir)
%RUN_ARCH Semicircular arch benchmark: all runs reported in the paper.
%
% Usage (from this directory):
%   matlab -batch "setup_paths; run_arch"
%
% Two-hinged semicircular arch of Yang and Shieh (1990), span 100 in, radius 50 in,
% E = 2000 psi, A = 10 in^2, Iz = 1 in^4, rigid-body-qualified force recovery,
% generalized displacement control (GDC), residual tolerance 1e-8.
%
% E1  vertical load at the node adjacent to the crown (offset pi/50), Fig. 10:
%       Ne = 26, lambda_1^1 = 0.1    main path
%       Ne = 26, lambda_1^1 = 0.05   halved initial increment
%       Ne = 50, lambda_1^1 = 0.1    refined mesh
% E5  vertical load at the crown (comparison with Xu and Mirmiran 1997):
%       Ne = 20 and Ne = 26, lambda_1^1 = 0.1
%
% Output in results/ (or res_dir):
%   <run>.csv                  converged states of each run
%   <run>.mat                  full record of each run (needed by the post-processing)
%   summary.csv                one row per run (steps, load and displacement turning points,
%                              mean iterations per step, ...)
%   fig8_comparison.csv        limit loads A-I against the values lettered in Fig. 8 of
%                              Yang and Shieh (1990) (E1 runs)
%   fig7_comparison.csv        limit loads against Fig. 7 of Yang and Shieh (1990) (E5 runs)
%   review_tables.md           the tables above in markdown
%   run_log.txt                MATLAB version, start time and elapsed time
% Expected run time: about 3 min on a desktop PC.

this_dir = fileparts(mfilename('fullpath'));
if nargin < 1 || isempty(res_dir)
    res_dir = fullfile(this_dir, 'results');
end
if ~exist(res_dir, 'dir'), mkdir(res_dir); end
t0 = tic;
fid = fopen(fullfile(res_dir, 'run_log.txt'), 'w');
fprintf(fid, 'MATLAB    : %s\n', version);
fprintf(fid, 'start     : %s\n', datestr(now));

o = struct('tol_abs', 1e-8, 'tol_rel', 1e-8, 'maxiter', 30, 'max_wall', 1500, 'max_steps', 20000);

o1 = o;
o1.runs = {'E2000', 26, 0.10; 'E2000', 26, 0.05; 'E2000', 50, 0.10};
infos = exp_A_E1(res_dir, o1);
fprintf(fid, 'E1 done   : %.1f s\n', toc(t0));

o5 = o;
o5.runs = {'E2000', 20, 0.10, 'RBR'; 'E2000', 26, 0.10, 'RBR'};
infos5 = exp_A_E5_sym(res_dir, o5);
fprintf(fid, 'E5 done   : %.1f s\n', toc(t0));

infos = [infos(:); infos5(:)];
for k = 1:numel(infos)
    [~, name, ext] = fileparts(infos(k).csv);
    infos(k).csv = [name, ext];            % file name only, no local path
end
writetable(struct2table(infos, 'AsArray', true), fullfile(res_dir, 'summary.csv'));
postprocess_arch_benchmark(res_dir, '');
fprintf(fid, 'total     : %.1f s\n', toc(t0));
fclose(fid);
fprintf('run_arch: results written to %s (%.1f s)\n', res_dir, toc(t0));
end
