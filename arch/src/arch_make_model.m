function model = arch_make_model(opts)
%ARCH_MAKE_MODEL Hinged semicircular arch, straight-beam discretisation.
%
% Case: Yang & Shieh (1990), AIAA J 28(12):2110-2116, Example 2 and Fig. 8.
%   half circle, span L = 2*R, radius R = 50 in
%   both ends hinged: the two translations are fixed, the rotation is free
%   crown vertical point load; the asymmetric case applies the load one nodal
%   spacing away from the crown (pi/50 = 3.6 deg), see Fig. 6 of that paper
%
% Discretisation
%   Ne = 26 : 25 equal straight elements, the central element divided into two
%             so that a node exists at the crown (the mesh of the 1990 paper)
%   Ne = 50 : 50 equal straight elements (the mesh of Harrison 1978)
%   In both meshes the node next to the crown lies at 3.6 deg from it.
%
% opts fields (defaults)
%   Ne        (26)
%   E         (2000)    psi
%   A         (10)      in^2
%   Iz        (1)       in^4
%   load_off  (true)    false: crown load; true: load one node from the crown
%   proper    ([])      when given, overrides [E A Iz]
%
% model fields
%   nodes0, elems, fixed, proper, crown_node, load_node,
%   crown_dof_uy, crown_dof_ux, load_dof_uy, name, params

if nargin < 1, opts = struct(); end
if ~isfield(opts, 'Ne'),       opts.Ne = 26;     end
if ~isfield(opts, 'E'),        opts.E = 2000;    end
if ~isfield(opts, 'A'),        opts.A = 10;      end
if ~isfield(opts, 'Iz'),       opts.Iz = 1;      end
if ~isfield(opts, 'load_off'), opts.load_off = true; end

R = 50;
Ne = opts.Ne;

switch Ne
    case 26
        lower = (0:12) * pi/25;                 % end node (-R,0) ... 86.4 deg
        phis  = [lower, pi/2, (13:25)*pi/25];   % crown inserted, then to 180 deg
    otherwise
        if mod(Ne, 2) ~= 0
            error('arch_make_model:Ne', ...
                'Ne must be 26 or an even number (crown must be a node).');
        end
        phis = (0:Ne) * pi/Ne;
end

xy = R * [cos(phis(:)), sin(phis(:))];
xy = flipud(xy);                                % node 1 at (-R,0)
Nn = size(xy, 1);

elems = [(1:Nn-1)', (2:Nn)'];

% crown node: the node of largest y (x = 0)
[~, crown_node] = max(xy(:, 2));

% node one spacing from the crown towards +x: smallest positive x
xc = xy(:, 1);
cand = find(xc > 1e-6);
[~, ioff] = min(xc(cand));
offset_node = cand(ioff);

if opts.load_off
    load_node = offset_node;      % asymmetric case, Fig. 8 of the 1990 paper
else
    load_node = crown_node;       % symmetric case, Fig. 7
end

% hinged ends: both translations fixed, rotation free
n1 = 1; nR = Nn;
fixed = [3*(n1-1)+(1:2), 3*(nR-1)+(1:2)]' ;

if isfield(opts, 'proper') && ~isempty(opts.proper)
    proper = opts.proper;
else
    proper = [opts.E, opts.A, opts.Iz];
end

model = struct();
model.nodes0      = xy;
model.elems       = elems;
model.fixed       = fixed;
model.proper      = proper;
model.crown_node  = crown_node;
model.load_node   = load_node;
model.crown_dof_ux = 3*(crown_node-1) + 1;
model.crown_dof_uy = 3*(crown_node-1) + 2;
model.load_dof_ux  = 3*(load_node-1) + 1;
model.load_dof_uy  = 3*(load_node-1) + 2;
model.name        = sprintf('arch_Ne%d%s', Ne, ternary(opts.load_off, '_off', '_sym'));
model.params = struct('R', R, 'L', 2*R, 'Ne', Ne, 'E', proper(1), ...
    'A', proper(2), 'Iz', proper(3), 'load_off', opts.load_off, ...
    'load_angle_deg', mod(atan2(xy(load_node,2), xy(load_node,1)), 2*pi)*180/pi);
model.params.load_offset_deg = 90 - model.params.load_angle_deg;
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
