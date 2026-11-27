function geom2 = arch_update_geom(geom1, U)
%ARCH_UPDATE_GEOM Total step increment U -> trial geometry (3 DOF per node,
%order [ux, uy, theta]).
Nn = size(geom1.xy, 1);
geom2.xy = geom1.xy + [U(1:3:end), U(2:3:end)];
geom2.th = geom1.th + U(3:3:end);
end
