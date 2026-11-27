function [he,T] = ElementLength2DB(x1,y1,x2,y2)
%ELEMENTLENGTH2DB Length he and 6x6 rotation matrix T of a 2-D beam element
% from node (x1,y1) to node (x2,y2); DOF order [ux, uy, theta] per node.
he = sqrt((x2-x1)*(x2-x1) + (y2-y1)*(y2-y1));
l=(x2-x1)/he;m=(y2-y1)/he;% l = cos, m = sin
T=[l m 0 0 0 0;
   -m l 0 0 0 0;
   0 0 1 0 0 0;
   0 0 0 l m 0;
   0 0 0 -m l 0;
   0 0 0 0 0 1];





