function ef2 = arch_recover_all(model, geom1, geom2, ef1, mode, proper)
%ARCH_RECOVER_ALL Element force recovery for one increment, total-step form.
%
% For each element, the forces at C1 are rebuilt from the stored triple
% [Fxb, Mza, Mzb] (rbr_force_from_internals), the natural deformations from
% C1 to the trial geometry C2 are extracted (rbr_natural_deform), and the
% forces at C2 are recovered by the rigid body rule (rbr_recover_force, with
% do_project = true). The stored triple is referred to the updated element axes.
%
% mode : 'RBR'  (see elem/rbr_recover_force.m)

Ne = size(model.elems, 1);
ef2 = zeros(Ne, 3);
for e = 1:Ne
    n1 = model.elems(e, 1);
    n2 = model.elems(e, 2);
    x1 = geom1.xy([n1; n2], 1);   y1 = geom1.xy([n1; n2], 2);
    x2 = geom2.xy([n1; n2], 1);   y2 = geom2.xy([n1; n2], 2);
    th1a = geom1.th(n1);  th1b = geom1.th(n2);
    th2a = geom2.th(n1);  th2b = geom2.th(n2);

    L1 = ElementLength2DB(x1(1), y1(1), x1(2), y1(2));

    f1 = rbr_force_from_internals(ef1(e,1), ef1(e,2), ef1(e,3), L1);
    [~, u_n] = rbr_natural_deform(x1, y1, th1a, th1b, x2, y2, th2a, th2b);

    f2 = rbr_recover_force(mode, f1, L1, proper(e,:), u_n, true);

    ef2(e, :) = [f2(4), f2(3), f2(6)];
end
end
