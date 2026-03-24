% DSM Parameters

% clear all

% Nt = 100; % number of time steps
Nparticles = 5000;
lambda = 0.785; %wavelength in um
wave_number = 2*pi/lambda;  
% tauc = 10; %decay time in us
% D = 1/(tauc*wave_number^2); % Diffusion coefficient in um^2/us
% delta_t = 1; %time step in us
sSize = 1.724; % speckle size in um   
% Nconfig = 5; 
sp=2;
NsampPerSpeckle = 4; % in 1D , so effectively its  NsampPerSpeckle^2 samples per speckle
G = 0.5; % DU/e

% Camera Parameters
Npixels = 10; % number of pixels in x and y

% Scattering Volume 
xmax = 1000; % um
ymax = 1000; % um
zmax = 1000; % um

% Camera Location
xcam = xmax/2; % center of camera in x in um
ycam = ymax/2; % center of camera in y in um
zcam = zmax*3; % position of camera in z in um

% Noise Parameters
QE = 0.3;         
flux = 0.1; %0.1 - 0.01; % photons/speckle/us


% d_from_fiber = 0.01*10^6; 
% core_radius=5;

% 

% photon_flux_per_speckle = 100000; %  10-30mm -> 100,000-10,000 photon/s