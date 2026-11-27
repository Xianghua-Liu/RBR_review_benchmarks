function infos = exp_A_E5_sym(res_dir, opts)
%EXP_A_E5_SYM E5: symmetric crown loading, for the comparison with Xu and Mirmiran (1997).
%
% Same arch as E1 (Yang & Shieh 1990, Example 2: half circle, span 100 in,
% R = 50 in, hinged ends with both translations fixed and the rotation free),
% but the vertical point load is applied AT THE CROWN, which is the load case of
% Fig. 7 of that paper and the load case of Harrison (1978) Fig. 6 and of
% Xu & Mirmiran (1997) section 5.2.
%
% Purpose. Xu and Mirmiran (1997), Comput Struct 62:1059-1071, section 5.2,
% Fig. 7 and Table 2, analysed this arch with twenty equal corotational straight
% beam elements and a modified Riks-Wempner procedure. E5 supplies results of
% the present implementation under the same element count (Ne = 20) and under
% the mesh of the 1990 paper (Ne = 26), so that the comparison in the review is
% made at the same discretisation and with the same parameter group as E1.
%
% Parameter group: 'E2000' (E = 2000 psi, A = 10 in^2, Iz = 1 in^4), as in E1.
%
% Meshes
%   Ne = 20 : 20 equal straight elements, nodal spacing 9 deg. The crown
%             (phi = 90 deg) is node 11 of the 21 nodes, so the crown load acts
%             at a node. Element count of Xu and Mirmiran (1997) section 5.2.
%   Ne = 26 : 25 equal elements with the central one divided, the mesh of the
%             1990 paper; the crown is node 14 of 27.
%
% Corrector: RBR for both meshes.
%
% lambda_1^1 = 0.1. Tracking stops at |P| = 190 lb, which covers the largest
% value lettered in Fig. 7 of the 1990 paper (G = -182.743 lb); the
% displacement, step count and wall clock limits are those of E1.

if nargin < 2, opts = struct(); end
if ~isfield(opts, 'tol_abs'),  opts.tol_abs = 1e-8; end
if ~isfield(opts, 'tol_rel'),  opts.tol_rel = 1e-8; end
if ~isfield(opts, 'maxiter'),  opts.maxiter = 30;   end
if ~isfield(opts, 'max_wall'), opts.max_wall = 1500; end
if ~isfield(opts, 'max_steps'), opts.max_steps = 20000; end
if ~isfield(opts, 'Pmax'),     opts.Pmax = 190; end
if ~isfield(opts, 'group'),    opts.group = 'E2000'; end

% run list: group, Ne, lambda_1^1, corrector
runs = { ...
    opts.group, 20, 0.10, 'RBR'; ...
    opts.group, 26, 0.10, 'RBR'};
if isfield(opts, 'runs') && ~isempty(opts.runs)
    runs = opts.runs;
end

infos = struct([]);
for k = 1:size(runs, 1)
    gname = runs{k, 1};
    Ne    = runs{k, 2};
    lam   = runs{k, 3};
    mode  = runs{k, 4};
    pg    = arch_param_group(gname);
    tag = sprintf('E5_%s_%s_Ne%d_lam%g', pg.name, mode, Ne, lam);
    model = arch_make_model(struct('Ne', Ne, 'E', pg.E, 'A', pg.A, ...
                                   'Iz', pg.Iz, 'load_off', false));
    if model.load_node ~= model.crown_node
        error('exp_A_E5_sym:loadNode', ...
            'the symmetric case requires the load at the crown node (Ne = %d)', Ne);
    end
    cfg = struct('experiment', 'E5', 'param_group', pg.name, ...
                 'E', pg.E, 'A', pg.A, 'Iz', pg.Iz, 'Ne', Ne, ...
                 'load_case', 'sym_crown', ...
                 'tol_abs', opts.tol_abs, 'tol_rel', opts.tol_rel, ...
                 'maxiter', opts.maxiter);
    trk = struct();
    trk.mode = mode;
    trk.lambda11 = lam;
    trk.proper = model.proper;
    trk.tol_abs = opts.tol_abs;
    trk.tol_rel = opts.tol_rel;
    trk.maxiter = opts.maxiter;
    trk.max_wall = opts.max_wall;
    trk.Pref = [];
    trk.stop = struct('Pmax', opts.Pmax, 'umax', 400, ...
                      'nmax', opts.max_steps, 'on_fail', true);
    fprintf('\n--- E5 %s (crown node %d of %d) ---\n', ...
        tag, model.crown_node, size(model.nodes0, 1));
    try
        R = arch_track(model, trk);
        info = arch_write_run(res_dir, tag, R, cfg);
        fprintf('   reason=%s  steps=%d  P_end=%.4f  v_end=%.4f  turns(P/v)=%d/%d  wall=%.1fs\n', ...
            R.reason, R.n_steps, R.lam_final, R.rows(end,4), ...
            R.extrema.n_load, R.extrema.n_disp, R.wall_s);
    catch ME
        info = failed_info(tag, cfg, mode, lam, ME);
        fprintf('   FAILED: %s\n', ME.message);
    end
    if isempty(infos), infos = info; else, infos(end+1) = info; end %#ok<AGROW>
end
end

function info = failed_info(tag, cfg, mode, lam, ME)
info = struct('run', tag, 'experiment', cfg.experiment, ...
    'param_group', cfg.param_group, 'E', cfg.E, 'A', cfg.A, 'Iz', cfg.Iz, ...
    'Ne', cfg.Ne, 'Nn', NaN, 'ndof', NaN, 'ndof_free', NaN, ...
    'load_case', cfg.load_case, 'corrector', mode, 'lambda11', lam, ...
    'tol_abs', cfg.tol_abs, 'tol_rel', cfg.tol_rel, 'maxiter', cfg.maxiter, ...
    'termination', sprintf('error:%s', ME.identifier), 'n_steps', 0, ...
    'P_end', NaN, 'v_crown_end', NaN, 'u_crown_end', NaN, ...
    'n_load_turning', 0, 'load_turning_P', '', ...
    'n_disp_turning', 0, 'avg_n_pass', NaN, 'max_n_pass', NaN, ...
    'n_nonconv', 0, 'wall_s', NaN, 'csv', '');
end
