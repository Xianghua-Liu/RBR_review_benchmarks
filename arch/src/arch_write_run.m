function info = arch_write_run(res_dir, tag, R, cfg)
%ARCH_WRITE_RUN Write one tracked path to results/<tag>.csv and .mat, and
%return one summary row (struct) for results/summary.csv.
%
% cfg: struct with the experiment label, the parameter group and the numerical
% settings, used for bookkeeping.

if ~exist(res_dir, 'dir'), mkdir(res_dir); end

T = array2table(R.rows, 'VariableNames', R.cols);
csv_path = fullfile(res_dir, [tag, '.csv']);
writetable(T, csv_path);

save(fullfile(res_dir, [tag, '.mat']), 'R', 'cfg');

lt = R.extrema.load_turning;

info = struct();
info.run            = tag;
info.experiment     = cfg.experiment;
info.param_group    = cfg.param_group;
info.E              = cfg.E;
info.A              = cfg.A;
info.Iz             = cfg.Iz;
info.Ne             = cfg.Ne;
info.Nn             = size(R.model.nodes0, 1);
info.ndof           = 3 * info.Nn;
info.ndof_free      = info.ndof - numel(R.model.fixed);
info.load_case      = cfg.load_case;
info.corrector      = R.mode;
info.lambda11       = R.lambda11;
info.tol_abs        = cfg.tol_abs;
info.tol_rel        = cfg.tol_rel;
info.maxiter        = cfg.maxiter;
info.termination    = R.reason;
info.n_steps        = R.n_steps;
info.P_end          = R.lam_final;
info.v_crown_end    = R.rows(end, 4);
info.u_crown_end    = R.rows(end, 5);
info.n_load_turning = R.extrema.n_load;
info.load_turning_P = mat2str_local(lt(:,3));
info.n_disp_turning = R.extrema.n_disp;
info.avg_n_pass     = mean(R.rows(2:end, 9));
info.max_n_pass     = max(R.rows(2:end, 9));
info.n_nonconv      = sum(R.rows(2:end, end) == 0);
info.wall_s         = R.wall_s;
info.csv            = csv_path;
end

function s = mat2str_local(x)
if isempty(x)
    s = '';
else
    s = mat2str(x(:)', 6);
end
end
