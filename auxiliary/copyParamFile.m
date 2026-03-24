dataDir = 'D:\Vika\DSM_Sim_Data\';
currTest = 'long_TwoTau_dt1us_Nt1600';
allSimDirs = dir([ dataDir filesep currTest '*' ]);

origFile = 'D:\Vika\DSM_Sim_Data\long_TwoTau_dt1us_Nt16000_Npixels50_dml02.local.biu.ac.il_27-Jul-2025_11_33_35\Params.mat';
for fi=2:numel(allSimDirs)
    copyfile(origFile,[dataDir filesep allSimDirs(fi).name]);    
end