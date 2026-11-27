function kg = rbr_kg_full(L, Fxb, Mza, Mzb, A, Iz)
%RBR_KG_FULL Complete 6x6 geometric stiffness for 2D Euler-Bernoulli beam.
%
% Source: Yang & Chiou (1987), Appendix II, Eq.(34).
% DOF order: [uxA, uyA, tzA, uxB, uyB, tzB]
% Force convention (Eq.21): {f} = [-Fxb, Fy, Mza, Fxb, -Fy, Mzb], Fy=(Mza+Mzb)/L.
%
% Rigid rotation check (sign from the matrix product): for
% ur = [0,0,th,0,L*th,th]',
%   kg*ur = [-Fy*th, -Fxb*th, 0, Fy*th, Fxb*th, 0]'
%
% Notes on entries (row-col, 1-based):
%   Axial block from Fxb: (1,1)=Fxb/L, (1,4)=-Fxb/L, (4,4)=Fxb/L
%   Moment-axial coupling from eta_xy / Mz terms (Appendix II):
%     (1,3)=-Mza/L, (1,6)=-Mzb/L, (3,4)=Mza/L, (4,6)=Mzb/L  (+sym)
%   Bending geometric (Fxb) + higher-order bowing (Iz*Fxb/A):
%     (2,2)=6*Fxb/(5L)+12*Iz*Fxb/(A*L^3), etc.

if nargin < 5 || isempty(A) || A <= 0
    A = 1.0; % bowing terms vanish only if caller sets Iz=0; keep finite A
end
if nargin < 6 || isempty(Iz)
    Iz = 0.0;
end

kg = zeros(6, 6);

% ----- row/col 1 (uxA) : Appendix II first row -----
kg(1,1) =  Fxb / L;                 % F_xB / L
kg(1,2) =  0;                       % 0
kg(1,3) = -Mza / L;                 % -M_zA / L   (eta_xy / M coupling)
kg(1,4) = -Fxb / L;                 % -F_xB / L
kg(1,5) =  0;                       % 0
kg(1,6) = -Mzb / L;                 % -M_zB / L   (eta_xy / M coupling)

% ----- row/col 2 (uyA) -----
kg(2,2) =  6*Fxb/(5*L) + 12*Iz*Fxb/(A*L^3);
kg(2,3) =  Fxb/10       +  6*Iz*Fxb/(A*L^2);
kg(2,4) =  0;
kg(2,5) = -6*Fxb/(5*L) - 12*Iz*Fxb/(A*L^3);
kg(2,6) =  Fxb/10       +  6*Iz*Fxb/(A*L^2);

% ----- row/col 3 (tzA) -----
kg(3,3) =  2*L*Fxb/15   +  4*Iz*Fxb/(A*L);
kg(3,4) =  Mza / L;                 % M_zA / L
kg(3,5) = -Fxb/10       -  6*Iz*Fxb/(A*L^2);
kg(3,6) = -L*Fxb/30     +  2*Iz*Fxb/(A*L);

% ----- row/col 4 (uxB) -----
kg(4,4) =  Fxb / L;
kg(4,5) =  0;
kg(4,6) =  Mzb / L;                 % M_zB / L

% ----- row/col 5 (uyB) -----
kg(5,5) =  6*Fxb/(5*L) + 12*Iz*Fxb/(A*L^3);
kg(5,6) = -Fxb/10       -  6*Iz*Fxb/(A*L^2);

% ----- row/col 6 (tzB) -----
kg(6,6) =  2*L*Fxb/15   +  4*Iz*Fxb/(A*L);

% Symmetry (Appendix II is stated as symmetrical)
kg = kg + triu(kg,1)';
% Ensure exact symmetry on diagonal already set; clear any 2*diag from the add:
% (triu add only off-diagonal, so diagonal unchanged -- OK)
end
