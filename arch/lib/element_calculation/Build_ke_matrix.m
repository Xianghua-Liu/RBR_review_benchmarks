function [ke_el] = Build_ke_matrix(ke_el,he,proper)

%--------------------------------------------------------------------------
% to calculate local stiffness matrix
%--------------------------------------------------------------------------
E=proper(1);
A=proper(2);
Iz=proper(3);
w1 = E*A/he;
w2 = 12*E*Iz/(he*he*he);
w3 = 6*E*Iz/(he*he);
w4 = 4*E*Iz/he;
w5 = 2*E*Iz/he;

ke_el(1,1)=w1;ke_el(1,4)=-w1;
ke_el(2,2)=w2;ke_el(2,3)=w3;ke_el(2,5)=-w2;ke_el(2,6)=w3;
ke_el(3,2)=w3;ke_el(3,3)=w4;ke_el(3,5)=-w3;ke_el(3,6)=w5;
ke_el(4,1)=ke_el(1,4);ke_el(4,4)=w1;
ke_el(5,2)=ke_el(2,5);ke_el(5,3)=ke_el(3,5);ke_el(5,5)=w2;ke_el(5,6)=-w3;
ke_el(6,2)=ke_el(2,6);ke_el(6,3)=ke_el(3,6);ke_el(6,5)=ke_el(5,6);ke_el(6,6)=w4;
end