
%% load relevant code base paths

addpath(genpath('.../phototagging_functions/')); %path to matlab/code/lab folder 


%% load data

load('.../testdatarun.mat')

%% Run ReaChR classification

%Depending on the dataset you will need to use a different method to
%determine ReaChR cell IDs. Generally three methods have worked for me:
%
%     1) Robust_Flag=0, nonreachr_percentile =95: - most conservative; 
%        best for datasets not a lot of ReaChR cells 
%     2) Robust_Flag=0, nonreachr_percentile =90: - when neither 1 or 3 work;
%     3) Robust_Flag=2 - least conservative; best for datasets with a lot
%        of ReaChR cells 
%
%Then use setdiff to test the weather the IDs for the less conservative
%method are ReaChR positive

signal_threshold = 0.1;
noise_start = 1.9;
noise_stop = 2.9;
y_limit = 250;

[coeff, cluster_data_avg, SN_data] = Reachr_transformation_AMR(datarun, ...
    'signal_threshold', signal_threshold, 'noise_start', noise_start, ...
    'noise_stop', noise_stop, 'flash_type', datarun.flash_type, 'is_save', false);

[classification, ~,reachr_cells_idx] = Reachr_classification_AMR(SN_data, cluster_data_avg,'R23_07', coeff, [],...
    'Robust_Flag',2,'nonreachr_percentile',95,'y_lim',y_limit,'numBins',500);

find(classification > 0)


% Save ReaChR cell IDs
datarun.reachr_cell_IDs_robust2 = datarun.cell_ids(reachr_cells_idx)



%% Plot ReaChR positive cell responses to LED

cell_ids = datarun.reachr_cell_IDs_robust2(1);


dt = 0.005; % 5 ms bins  
y_limit = 300;
x_time_lim = 0.5;
offset = 0.1; 


trigS_R = [2,3,4,5,6,7,8,9];
trigS_P = [11,12,13];



for i=1:length(cell_ids);
  
    %plot raster
    hf = figure('Color','w',Renderer='painters',RendererMode='manual',GraphicsSmoothing='on');  
    hf.Position = [100,300, 600, 450];
    plot_ReaChR_raster(datarun, cell_ids(i), datarun.all_trigtimes, datarun.all_flash_type, trigS_R, trigS_P,'xlim',x_time_lim);

    %plot PSTH
    hf = figure('Color','w',Renderer='painters',RendererMode='manual',GraphicsSmoothing='on');  
    hf.Position = [750,300, 600, 450];
    plot_ReaChR_PSTH(datarun, cell_ids(i), datarun.all_trigtimes, datarun.all_flash_type, trigS_R, trigS_P,'ylim',y_limit,'xlim',x_time_lim);



end


