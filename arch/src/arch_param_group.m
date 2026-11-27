function p = arch_param_group(name)
%ARCH_PARAM_GROUP Material and section data of the arch example.
%
% 'E2000'      E = 2000 psi, A = 10 in^2, Iz = 1 in^4 (Yang and Shieh 1990).
%              This retains the ratio EI/(EA L^2) = 1E-5 of the semicircular
%              arch of Harrison (1978) and reproduces the buckling coefficient
%              W = 40.6 EI/L^2 of the symmetric peak (Austin and Ross 1976,
%              quoted by Harrison 1978 p. 287) and the lettered limit loads of
%              Yang and Shieh (1990) Figs. 7 and 8.

switch lower(name)
    case 'e2000'
        p = struct('name', 'E2000', 'E', 2000, 'A', 10, 'Iz', 1, ...
            'note', 'E = 2000 psi, A = 10 in^2, Iz = 1 in^4; EI/(EA L^2) = 1E-5 as in Harrison (1978)');
    otherwise
        error('arch_param_group:unknown', 'unknown parameter group "%s"', name);
end
end
