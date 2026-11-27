function [theta_r, u_n, L1, L2] = rbr_natural_deform(x1, y1, th1a, th1b, ...
                                                      x2, y2, th2a, th2b)
%RBR_NATURAL_DEFORM Rigid / natural decomposition (Yang & Chiou 1987 Eq.26-30).
%
% Inputs: endpoint coordinates and end rotations (GLOBAL) at C1 and C2.
%   x1,y1,x2,y2 : 2x1 endpoint coordinates [nodeA; nodeB]
%   th*a, th*b  : end rotations (global, rad)
%
% Outputs (UL incremental quantities referred to C1 local axes):
%   theta_r : rigid chord rotation beta = atan2(y_bar, x_bar)  [Eq.28]
%   u_n     : natural deformation <0, 0, theta_A, u_B, 0, theta_B>' [Eq.26]
%   L1, L2  : lengths at C1 and C2
%
% Natural elongation:
%   Exact Belytschko-Hsieh stable form (preferred):
%     u_B = [(2L+uxAB)*uxAB + uyAB^2] / (L + L2)  = L2 - L
%   Yang & Chiou (1987) Eq.(29) printed the small-strain proxy with
%   denominator 2L; we use the exact/stable form (identical to O(u^2)).

dx1 = x1(2) - x1(1);
dy1 = y1(2) - y1(1);
L1  = hypot(dx1, dy1);
c1  = dx1 / L1;
s1  = dy1 / L1;

dx2 = x2(2) - x2(1);
dy2 = y2(2) - y2(1);
L2  = hypot(dx2, dy2);

% Incremental end displacements GLOBAL -> C1 local
uxA_g = x2(1) - x1(1);
uyA_g = y2(1) - y1(1);
uxB_g = x2(2) - x1(2);
uyB_g = y2(2) - y1(2);

uxA =  c1*uxA_g + s1*uyA_g;
uyA = -s1*uxA_g + c1*uyA_g;
uxB =  c1*uxB_g + s1*uyB_g;
uyB = -s1*uxB_g + c1*uyB_g;

uxAB = uxB - uxA;
uyAB = uyB - uyA;

x_bar = L1 + uxAB;
y_bar = uyAB;
theta_r = atan2(y_bar, x_bar);   % beta in Eq.(28)

dthA = th2a - th1a;
dthB = th2b - th1b;
tha_n = dthA - theta_r;          % Eq.(27a)
thb_n = dthB - theta_r;          % Eq.(27b)

% Exact chord elongation (stable Belytschko-Hsieh)
ub = ((2*L1 + uxAB)*uxAB + uyAB*uyAB) / (L1 + L2);

u_n = [0; 0; tha_n; ub; 0; thb_n];
end
