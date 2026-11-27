function [x, Kmod] = arch_solve_bc(K, b, fixed)
%ARCH_SOLVE_BC Solve K x = b with the listed DOFs prescribed to zero.
% The rows and columns of the fixed DOFs are removed and replaced by a unit
% diagonal.
n = size(K, 1);
Kmod = K;
bmod = b(:);
fixed = fixed(:)';
Kmod(fixed, :) = 0;
Kmod(:, fixed) = 0;
for i = fixed
    Kmod(i, i) = 1;
end
bmod(fixed) = 0;
x = Kmod \ bmod;
end
