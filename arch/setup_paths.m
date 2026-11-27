function setup_paths()
%SETUP_PATHS Add the arch benchmark sources and the frame element library to the MATLAB path.
this_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(this_dir, 'src'));
addpath(fullfile(this_dir, 'lib', 'elem'));
addpath(fullfile(this_dir, 'lib', 'solver'));
addpath(fullfile(this_dir, 'lib', 'element_calculation'));
end
