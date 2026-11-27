function f = rbr_force_from_internals(Fxb, Mza, Mzb, L)
%RBR_FORCE_FROM_INTERNALS Build 6x1 self-equilibrated local force vector.
% Convention: Yang & Chiou (1987) Eq.(21).
Fy = (Mza + Mzb) / L;
f = [-Fxb; Fy; Mza; Fxb; -Fy; Mzb];
end
