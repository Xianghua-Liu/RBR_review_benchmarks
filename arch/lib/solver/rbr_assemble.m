function [Kt, Fint, elem_cache] = rbr_assemble(model, geom, elem_force, proper_use)
%RBR_ASSEMBLE Global tangent Kt = sum T'*(ke+kg_full)*T and internal force.
%
% The tangent uses the complete [kg] of rbr_kg_full.m.
%
% model.nodes0 : Nn x 2 original coords (unused here)
% model.elems  : Ne x 2 element connectivity (1-based)
% model.fixed  : list of fixed global DOF indices (1-based, 3 DOF/node)
% geom.xy      : Nn x 2 current nodal coordinates
% geom.th      : Nn x 1 current nodal rotations (global)
% elem_force   : Ne x 3  [Fxb, Mza, Mzb] in current local axes
% proper_use   : Ne x 3  [E, A, Iz] or 1 x 3 broadcast

Nn = size(geom.xy, 1);
Ne = size(model.elems, 1);
ndof = 3 * Nn;
Kt = zeros(ndof, ndof);
Fint = zeros(ndof, 1);
elem_cache = repmat(struct('L',0,'T',eye(6),'ke',zeros(6),'kg',zeros(6), ...
    'f_loc',zeros(6,1),'dof',zeros(1,6)), Ne, 1);

if size(proper_use, 1) == 1
    proper_use = repmat(proper_use, Ne, 1);
end

for e = 1:Ne
    n1 = model.elems(e, 1);
    n2 = model.elems(e, 2);
    xy1 = geom.xy(n1, :);
    xy2 = geom.xy(n2, :);
    [L, T] = ElementLength2DB(xy1(1), xy1(2), xy2(1), xy2(2));
    pr = proper_use(e, :);
    E = pr(1); A = pr(2); Iz = pr(3); %#ok<NASGU>

    ke = zeros(6, 6);
    ke = Build_ke_matrix(ke, L, pr);

    Fxb = elem_force(e, 1);
    Mza = elem_force(e, 2);
    Mzb = elem_force(e, 3);
    kg = rbr_kg_full(L, Fxb, Mza, Mzb, A, Iz);
    f_loc = rbr_force_from_internals(Fxb, Mza, Mzb, L);

    ke_g = T' * (ke + kg) * T;
    f_g  = T' * f_loc;

    dof = [3*(n1-1)+(1:3), 3*(n2-1)+(1:3)];
    Kt(dof, dof) = Kt(dof, dof) + ke_g;
    Fint(dof) = Fint(dof) + f_g;

    elem_cache(e).L = L;
    elem_cache(e).T = T;
    elem_cache(e).ke = ke;
    elem_cache(e).kg = kg;
    elem_cache(e).f_loc = f_loc;
    elem_cache(e).dof = dof;
end
end
