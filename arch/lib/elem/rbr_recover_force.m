function f2_local = rbr_recover_force(mode, f1_local, L, proper, u_n, do_project)
%RBR_RECOVER_FORCE Element force recovery by the rigid body rule (corrector).
%
% The forces at C1 are taken as acting on the rigidly rotated element at C2,
% and the increment is computed from the natural deformations only
% (Yang and Chiou 1987, Eqs. 31-32):
%   f2 = f1 + (ke + kg) * u_n
% f1 is referred to the local axes at C1 and f2 to the rotated axes at C2;
% u_n is given by rbr_natural_deform.m.
%
% mode       : 'RBR' (the only option; written to the output files as the corrector label)
% do_project : optional, default true. Rebuilds the self-equilibrated force
%              vector from (Fxb, Mza, Mzb), Eq. (21).

if nargin < 6 || isempty(do_project), do_project = true; end
if ~strcmpi(mode, 'RBR')
    error('rbr_recover_force: only the RBR recovery is included (mode = "%s").', mode);
end

A  = proper(2);
Iz = proper(3);

ke = zeros(6, 6);
ke = Build_ke_matrix(ke, L, proper);

Fxb = f1_local(4);
Mza = f1_local(3);
Mzb = f1_local(6);

kg = rbr_kg_full(L, Fxb, Mza, Mzb, A, Iz);
f2_local = f1_local(:) + (ke + kg) * u_n(:);

if do_project
    Fxb2 = 0.5 * (f2_local(4) - f2_local(1));
    Mza2 = f2_local(3);
    Mzb2 = f2_local(6);
    Fy2  = (Mza2 + Mzb2) / L;
    f2_local = [-Fxb2; Fy2; Mza2; Fxb2; -Fy2; Mzb2];
end
end
