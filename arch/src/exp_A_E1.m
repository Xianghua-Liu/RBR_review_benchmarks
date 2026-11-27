function infos = exp_A_E1(res_dir, opts)
%EXP_A_E1 E1: main GDC reproduction of the arch of the 1990 paper.
%
% Case of Yang & Shieh (1990), Example 2 / Fig. 8: half circle, span 100 in,
% R = 50 in, hinged ends (both translations fixed, rotation free), crown load
% displaced one nodal spacing (pi/50 = 3.6 deg) from the crown. RBR corrector.
%
% Parameter group (arch_param_group.m): 'E2000', E = 2000 psi, A = 10 in^2,
% Iz = 1 in^4, which keeps Harrison's EI/(EA L^2) = 1E-5.
%
% Meshes: Ne = 26 (25 equal straight elements with the central one divided, the
% mesh of the 1990 paper) and Ne = 50 (Harrison's mesh). Initial load factor
% lambda_1^1 = 0.1 and its half. Tracking stops at |P| = 106 lb, which covers
% the highest value lettered in Fig. 8 (105.949 lb).

if nargin < 2, opts = struct(); end
if ~isfield(opts, 'tol_abs'),  opts.tol_abs = 1e-8; end
if ~isfield(opts, 'tol_rel'),  opts.tol_rel = 1e-8; end
if ~isfield(opts, 'maxiter'),  opts.maxiter = 30;   end
if ~isfield(opts, 'max_wall'), opts.max_wall = 1500; end
if ~isfield(opts, 'max_steps'), opts.max_steps = 20000; end
if ~isfield(opts, 'Pmax'),     opts.Pmax = 106; end

% run list: group, Ne, lambda_1^1
runs = { ...
    'E2000',   26, 0.10; ...
    'E2000',   26, 0.05; ...
    'E2000',   50, 0.10; ...
    'E2000',   50, 0.05};
if isfield(opts, 'runs') && ~isempty(opts.runs)
    runs = opts.runs;
end

infos = struct([]);
for k = 1:size(runs, 1)
    gname = runs{k, 1};
    Ne    = runs{k, 2};
    lam   = runs{k, 3};
    pg    = arch_param_group(gname);
    tag   = sprintf('E1_%s_RBR_Ne%d_lam%g', gname, Ne, lam);
    model = arch_make_model(struct('Ne', Ne, 'E', pg.E, 'A', pg.A, ...
                                   'Iz', pg.Iz, 'load_off', true));
    cfg = struct('experiment', 'E1', 'param_group', pg.name, ...
                 'E', pg.E, 'A', pg.A, 'Iz', pg.Iz, 'Ne', Ne, ...
                 'load_case', 'asym_offset_3p6deg', ...
                 'tol_abs', opts.tol_abs, 'tol_rel', opts.tol_rel, ...
                 'maxiter', opts.maxiter);
    trk = struct();
    trk.mode = 'RBR';
    trk.lambda11 = lam;
    trk.proper = model.proper;
    trk.tol_abs = opts.tol_abs;
    trk.tol_rel = opts.tol_rel;
    trk.maxiter = opts.maxiter;
    trk.max_wall = opts.max_wall;
    trk.Pref = [];
    trk.stop = struct('Pmax', opts.Pmax, 'umax', 400, ...
                      'nmax', opts.max_steps, 'on_fail', true);
    fprintf('\n--- E1 %s ---\n', tag);
    try
        R = arch_track(model, trk);
        info = arch_write_run(res_dir, tag, R, cfg);
        fprintf('   reason=%s  steps=%d  P_end=%.4f  v_end=%.4f  turns(P/v)=%d/%d  wall=%.1fs\n', ...
            R.reason, R.n_steps, R.lam_final, R.rows(end,4), ...
            R.extrema.n_load, R.extrema.n_disp, R.wall_s);
    catch ME
        info = failed_info(tag, cfg, ME);
        fprintf('   FAILED: %s\n', ME.message);
    end
    if isempty(infos), infos = info; else, infos(end+1) = info; end %#ok<AGROW>
end
end

function info = failed_info(tag, cfg, ME)
info = struct('run', tag, 'experiment', cfg.experiment, ...
    'param_group', cfg.param_group, 'E', cfg.E, 'A', cfg.A, 'Iz', cfg.Iz, ...
    'Ne', cfg.Ne, 'Nn', NaN, 'ndof', NaN, 'ndof_free', NaN, ...
    'load_case', cfg.load_case, 'corrector', 'RBR', 'lambda11', NaN, ...
    'tol_abs', cfg.tol_abs, 'tol_rel', cfg.tol_rel, 'maxiter', cfg.maxiter, ...
    'termination', sprintf('error:%s', ME.identifier), 'n_steps', 0, ...
    'P_end', NaN, 'v_crown_end', NaN, 'u_crown_end', NaN, ...
    'n_load_turning', 0, 'load_turning_P', '', ...
    'n_disp_turning', 0, 'avg_n_pass', NaN, 'max_n_pass', NaN, ...
    'n_nonconv', 0, 'wall_s', NaN, 'csv', '');
end
