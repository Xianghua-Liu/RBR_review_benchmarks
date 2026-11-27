function [geom2, ef2, gst2, rec] = arch_gdc_step(model, geom1, ef1, gst, opts)
%ARCH_GDC_STEP One increment of the generalized displacement control (GDC) method.
%
% Reference: Yang YB, Shieh MS (1990), "Solution method for nonlinear problems
% with multiple critical points", AIAA J 28(12):2110-2116.
% Equations implemented (numbering of that paper):
%   Eq. (3a)  [K]_{j-1} {u1}_j = {P}
%   Eq. (3b)  [K]_{j-1} {u2}_j = {R}_{j-1}
%   Eq. (4)   {u}_j = lambda_j {u1}_j + {u2}_j
%   Eq. (30)  lambda_j = -<{u1}_1^{i-1}, {u2}_j> / <{u1}_1^{i-1}, {u1}_j>   (j>1)
%   Eq. (33)  GSP = <{u1}_1^1, {u1}_1^1> / <{u1}_1^{i-1}, {u1}_1^i>
%   Eq. (34)  lambda_1^i = lambda_1^1 (GSP)^{1/2}   (magnitude |.|, sign reversed
%             when GSP < 0, per step 2d of the algorithm in that paper)
% For i = 1 the note after Eq. (30) is used: {u1}_1^{0} = {u1}_1^1, so that the
% corrector reference vector of the first increment equals that increment's {u1}.
%
% The tangent is [ke] + [kg]; the element forces are recovered by the RBR
% (natural deformation, arch_recover_all.m).
%
% gst (state at the start of the increment) fields
%   i             step index (1-based)
%   lambda_tot    accumulated load factor at the start of the increment
%   lambda1_prev  signed lambda_1 of the previous increment
%   u1_first      {u1}_1^1 of the first increment ([] on the first step)
%   u1_prev       {u1}_1^{i-1} of the previous increment
%
% opts fields: mode, proper, Pref, lambda11, tol_abs, tol_rel, maxiter, verbose

Nn    = size(geom1.xy, 1);
ndof  = 3 * Nn;
fixed = model.fixed(:)';
free  = setdiff((1:ndof)', fixed);
Ne    = size(model.elems, 1);

proper = opts.proper;
if size(proper, 1) == 1
    proper = repmat(proper, Ne, 1);
end
Pref = opts.Pref(:);

sgn = @(x) (x >= 0) - (x < 0);

% ---------------------------------------------------------------- predictor
[Kt, ~] = rbr_assemble(model, geom1, ef1, proper);
[u1, ~] = arch_solve_bc(Kt, Pref, fixed);

if gst.i == 1
    GSP      = 1;
    lambda1  = opts.lambda11;      % prescribed signed value, Eq. (34) with GSP = 1
    u1_first = u1;
    u1_ref   = u1;                 % note after Eq. (30)
else
    den32    = gst.u1_prev' * u1;
    GSP      = (gst.u1_first' * gst.u1_first) / den32;
    if ~isfinite(GSP) || den32 == 0
        error('arch_gdc_step:gsp', 'GSP denominator is zero or non-finite.');
    end
    lambda1  = sgn(gst.lambda1_prev) * sgn(GSP) * abs(opts.lambda11) * sqrt(abs(GSP));
    u1_first = gst.u1_first;
    u1_ref   = gst.u1_prev;
end

U_step  = lambda1 * u1;
lam_tot = gst.lambda_tot + lambda1;
geom_t  = arch_update_geom(geom1, U_step);

% ---------------------------------------------------------------- corrector
converged = false;
n_pass    = 1;         % assembled states, the predictor being the first
n_corr    = 0;         % lambda corrections
res_hist  = [];
rnorm     = NaN;
for j = 2:opts.maxiter
    n_pass = n_pass + 1;
    ef_t = arch_recover_all(model, geom1, geom_t, ef1, opts.mode, proper);
    [Kt2, Fint2] = rbr_assemble(model, geom_t, ef_t, proper);
    R = lam_tot * Pref - Fint2;
    R(fixed) = 0;
    rnorm = norm(R(free));
    res_hist(end+1) = rnorm; %#ok<AGROW>

    refn = max(norm(Pref(free)) * max(abs(lam_tot), 1.0), 1.0);
    if (rnorm <= opts.tol_abs) || (rnorm <= opts.tol_rel * refn)
        converged = true;
        break;
    end

    [u1j, ~] = arch_solve_bc(Kt2, Pref, fixed);
    [u2j, ~] = arch_solve_bc(Kt2, R, fixed);
    den30 = u1_ref' * u1j;
    if ~isfinite(den30) || abs(den30) < realmin
        error('arch_gdc_step:corrector', ...
            'GDC corrector denominator <u1,u1_j> is zero at step %d.', gst.i);
    end
    lambda_j = -(u1_ref' * u2j) / den30;
    U_step   = U_step + lambda_j * u1j + u2j;
    lam_tot  = lam_tot + lambda_j;
    geom_t   = arch_update_geom(geom1, U_step);
    n_corr   = n_corr + 1;

    if opts.verbose
        fprintf('   step %d iter %d: rnorm=%.3e lambda_j=%.4e lam_tot=%.4e\n', ...
            gst.i, j, rnorm, lambda_j, lam_tot);
    end
end

% final state (recovery at the accepted geometry)
ef2   = arch_recover_all(model, geom1, geom_t, ef1, opts.mode, proper);
geom2 = geom_t;

gst2 = gst;
gst2.i            = gst.i + 1;
gst2.lambda_tot   = lam_tot;
gst2.lambda1_prev = lambda1;
gst2.u1_first     = u1_first;
gst2.u1_prev      = u1;
if gst.i == 1
    gst2.u1_first = u1;
end

rec = struct('step', gst.i, 'lambda_step', lambda1, 'lambda_total', lam_tot, ...
    'GSP', GSP, 'n_pass', n_pass, 'n_corr', n_corr, 'rnorm', rnorm, ...
    'converged', converged, 'res_hist', res_hist, 'U_step', U_step);
end
