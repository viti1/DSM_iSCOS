function outputFile = AnalyzeSeveralRuns(dataDir,currTest,nPixelsArr,readNoise,flux)

% example for input:
% outputFile = AnalyzeSeveralRuns('D:\Vika\OneDrive - Bar Ilan University\DSM_Sim_Data','TwoTau_dt1us_Nt3000_Npixels100_',[100],[2.5,10,25,50],0.1)
dataDir ='D:\Vika\OneDrive - Bar Ilan University\DSM_Sim_Data';
currTest = 'TwoTau_dt1us_Nt3000_Npixels100_';
nPixelsArr = [ 25 50 ];
readNoise = [2.5 10 25 50];
flux = 0.25;
QE = 0.45;
sp = 1 ;
G = 1;

addpath('.\auxiliary')
K2noNoise_tau1 = []; Kf2_tau1 = []; K2noNoise_tau2 = []; Kf2_tau2=[];
Nconfig = 0;
allSimDirs = dir([ dataDir filesep currTest '*' ]);

if isempty(allSimDirs) 
    error(['No match files found : '  dataDir filesep currTest '*' ] )
end
%%
start = (tic);
for si = 1:numel(allSimDirs)
    simDir  = [dataDir filesep allSimDirs(si).name ];
    disp(allSimDirs(si).name);
    
    paramFile = dir([simDir filesep 'Params.mat']);
    if isempty(paramFile)
        paramFile = dir([simDir filesep 'Contrast_*.mat']);
        if isempty(paramFile)
            disp(['No Contrast_*.mat file']);
            continue; 
        end
    end 
    P = load([simDir filesep paramFile(1).name]);
    P.QE = QE;
    P.G = G;
    P.sp = sp;
    
    if ~exist('rho_arr','var') % it's the first folder with data
        rho_arr = P.rho_arr;
%         readNoise = P.readNoise;
        tau2 = P.tau2;
        tau1 = P.tau1;
        Nt = P.Nt;
        Npixels = P.Npixels;
        delta_t = P.delta_t;
        timesToSave = P.timesToSave;
        if timesToSave(end) < Nt*delta_t
            timesToSave(end+1) = Nt*delta_t; %#ok<SAGROW>
        end
    else
        if ~isequal(rho_arr,P.rho_arr); continue; end
%         if ~isequal(readNoise,P.readNoise); continue; end
    end

    files1 = dir([simDir filesep 'Tau10Esamp*.mat']);
    files2 = dir([simDir filesep 'Tau20Esamp*.mat']);
    nFiles = min(numel(files1),numel(files2));

    [Kf2_tau1_curr , Kf2_tau2_curr ] = InitNaN([nFiles numel(rho_arr),numel(readNoise),numel(nPixelsArr),numel(timesToSave)]); 
    [K2noNoise_tau1_curr , K2noNoise_tau2_curr ] = InitNaN([nFiles numel(P.rho_arr),numel(nPixelsArr),numel(timesToSave)]); 

    parfor fi = 1:nFiles
        fprintf('Tau1: file %d \n',fi );
        [ ~, Kf2_tau1_curr(fi,:,:,:,:) , K2noNoise_tau1_curr(fi,:,:,:) ]  = calcK2_perNpixels_perExpT([simDir filesep files1(fi).name],P,readNoise,nPixelsArr,flux);
    end
    parfor fi = 1:nFiles
        fprintf('Tau2: file %d \n',fi );
        [ ~, Kf2_tau2_curr(fi,:,:,:,:) , K2noNoise_tau2_curr(fi,:,:,:) ]  = calcK2_perNpixels_perExpT([simDir filesep files2(fi).name],P,readNoise,nPixelsArr,flux);
    end
    
    K2noNoise_tau1 = cat(1, K2noNoise_tau1 , K2noNoise_tau1_curr) ;
    K2noNoise_tau2 = cat(1, K2noNoise_tau2 , K2noNoise_tau2_curr) ;
    Kf2_tau1 = vertcat(Kf2_tau1, Kf2_tau1_curr ); %#ok<AGROW>
    Kf2_tau2 = vertcat(Kf2_tau2, Kf2_tau2_curr ); %#ok<AGROW>
    Nconfig = Nconfig + nFiles;
    % ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
end
disp(currTest);
disp(['Time to analyze N=' num2str(Nconfig) ' : ' num2str(toc(start)/60) ' min'])

outFolder = ['.' filesep 'Graphs' filesep strrep(currTest,'*','')];
if ~exist(outFolder,'dir'); mkdir(outFolder); end
outputFile = [outFolder  filesep 'ThI_round_flux' num2str(flux) '_N' num2str(Nconfig) ' ' strrep( char(datetime()) ,':','-') '.mat'];

P.flux = flux;
save(outputFile,'K2noNoise_tau1','K2noNoise_tau2','Kf2_tau1','Kf2_tau2','Nconfig','tau2','tau1',...
    'Nt','Npixels','delta_t','timesToSave','rho_arr','nPixelsArr','readNoise','allSimDirs','timesToSave','P');

if ~isequal(size(Kf2_tau1),size(Kf2_tau1))
    error('~isequal(size(Kf2_tau1),size(Kf2_tau1))');
end

