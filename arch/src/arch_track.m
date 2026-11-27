function R = arch_track(model, opts)
%ARCH_TRACK Path tracking of the arch with the GDC method (Yang & Shieh 1990).
%
% One increment per outer step; each increment is solved by arch_gdc_step.
% Terminates on any of: |lambda_total| >= stop.Pmax, |crown vertical
% displacement| >= stop.umax, step count >= stop.nmax, wall time >
% opts.max_wall, or a non-converged increment (stop.on_fail = true).
%
% Displacement sign convention: v is positive downwards (the direction of the
% applied load), matching the load-deflection curves of the 1990 paper.
%
% R fields: arrays over the tracked path, termination reason, extrema.
% See results/<tag>.csv for the exported columns.

if ~isfield(opts, 'mode'),     opts.mode = 'RBR';  end
if ~isfield(opts, 'lambda11'), opts.lambda11 = 0.1; end
if ~isfield(opts, 'proper'),   opts.proper = model.proper; end
if ~isfield(opts, 'tol_abs'),  opts.tol_abs = 1e-8; end
if ~isfield(opts, 'tol_rel'),  opts.tol_rel = 1e-8; end
if ~isfield(opts, 'maxiter'),  opts.maxiter = 30; end
if ~isfield(opts, 'max_wall'), opts.max_wall = 1500; end
if ~isfield(opts, 'verbose'),  opts.verbose = false; end
if ~isfield(opts, 'stop'),     opts.stop = struct(); end
if ~isfield(opts.stop, 'Pmax'), opts.stop.Pmax = Inf; end
if ~isfield(opts.stop, 'umax'), opts.stop.umax = Inf; end
if ~isfield(opts.stop, 'nmax'), opts.stop.nmax = 5000; end
if ~isfield(opts.stop, 'on_fail'), opts.stop.on_fail = true; end
    if ~isfield(opts, 'Pref') || isempty(opts.Pref)
        if isfield(model, 'load_dof_uy')
            ldof = model.load_dof_uy;
        else
            ldof = model.crown_dof_uy;
        end
        Pref = zeros(3*size(model.nodes0,1), 1);
        Pref(ldof) = -1;                         % unit downward load
        opts.Pref = Pref;
    end

Nn    = size(model.nodes0, 1);
Ne    = size(model.elems, 1);
ndof  = 3 * Nn;

geom        = struct('xy', model.nodes0, 'th', zeros(Nn,1));
ef          = zeros(Ne, 3);
gst         = struct('i', 1, 'lambda_tot', 0, 'lambda1_prev', 0, ...
                     'u1_first', [], 'u1_prev', []);
crown       = model.crown_node;
if isfield(model, 'load_node')
    loadn = model.load_node;
else
    loadn = model.crown_node;
end

cols = {'step', 'lambda_step', 'lambda_total', 'v_crown', 'u_crown', ...
        'v_load', 'u_load', 'GSP', 'n_pass', 'n_corr', 'rnorm', 'converged'};

step_n   = 0;
lam_step = 0; lam_tot = 0;
v_crown  = 0; u_crown = 0; v_load = 0; u_load = 0;
GSP = 1; n_pass = 1; n_corr = 0; rnorm = 0; conv = true;

rec0 = [0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1];
rows = rec0;

t0 = tic;
reason = 'nmax';
for i = 1:opts.stop.nmax
    gst.i = i;
    try
        [geom, ef, gst, rec] = arch_gdc_step(model, geom, ef, gst, opts);
    catch ME
        rows = [rows; cols_nan_or_last(i)]; %#ok<AGROW>
        reason = sprintf('error:%s', ME.identifier);
        break;
    end

    step_n   = i;
    lam_step = rec.lambda_step;
    lam_tot  = rec.lambda_total;
    GSP      = rec.GSP;
    n_pass   = rec.n_pass;
    n_corr   = rec.n_corr;
    rnorm    = rec.rnorm;
    conv     = rec.converged;

    v_crown = model.nodes0(crown,2) - geom.xy(crown,2);
    u_crown = geom.xy(crown,1) - model.nodes0(crown,1);
    v_load  = model.nodes0(loadn,2) - geom.xy(loadn,2);
    u_load  = geom.xy(loadn,1) - model.nodes0(loadn,1);

    rows = [rows; step_n, lam_step, lam_tot, v_crown, u_crown, v_load, u_load, ...
            GSP, n_pass, n_corr, rnorm, double(conv)]; %#ok<AGROW>

    if opts.verbose
        fprintf('step %4d  lam=%10.5f  v=%9.4f  u=%9.4f  GSP=%9.4f  it=%d/%d  r=%.2e  conv=%d\n', ...
            i, lam_tot, v_crown, u_crown, GSP, n_pass, n_corr, rnorm, conv);
    end

    if ~conv && opts.stop.on_fail
        reason = 'nonconverged';
        break;
    end
    if abs(lam_tot) >= opts.stop.Pmax
        reason = 'Pmax';
        break;
    end
    if abs(v_crown) >= opts.stop.umax
        reason = 'umax';
        break;
    end
    if toc(t0) > opts.max_wall
        reason = 'wallclock';
        break;
    end
end

R = struct();
R.mode       = opts.mode;
R.lambda11   = opts.lambda11;
R.rows       = rows;
R.cols       = cols;
R.reason     = reason;
R.wall_s     = toc(t0);
R.n_steps    = step_n;
R.nlambdas   = size(rows, 1);
R.geom_final = geom;
R.ef_final   = ef;
R.lam_final  = lam_tot;
R.converged_all = all(rows(:, end) == 1);
R.model      = model;
R.extrema    = arch_path_extrema(rows(:, 3), rows(:, 4));
end

function r = cols_nan_or_last(i)
r = [i, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, 0];
end
