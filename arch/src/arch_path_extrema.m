function ex = arch_path_extrema(lam, v)
%ARCH_PATH_EXTREMA Turning points of a tracked load-deflection path.
%
% A load turning point (limit point of the curve P(v)) is a sign change of the
% step-to-step load increment; a displacement turning point is a sign change of
% the step-to-step displacement increment. Both are reported with the step
% index at which they occur. No closed-loop count is inferred.
%
% lam, v: path arrays including the initial (unloaded) state at step 0.

lam = lam(:);
v   = v(:);
n   = numel(lam);
ex = struct('load_turning', zeros(0,3), 'disp_turning', zeros(0,3), ...
            'n_load', 0, 'n_disp', 0);

if n < 3
    return;
end
k = (2:n-1)';
d1 = lam(k) - lam(k-1);
d2 = lam(k+1) - lam(k);
idx = k(d1 .* d2 < 0);
ex.load_turning = [idx, v(idx), lam(idx)];   % [step, v, load]

e1 = v(k) - v(k-1);
e2 = v(k+1) - v(k);
idxv = k(e1 .* e2 < 0);
ex.disp_turning = [idxv, v(idxv), lam(idxv)];

ex.n_load = size(ex.load_turning, 1);
ex.n_disp = size(ex.disp_turning, 1);
end
