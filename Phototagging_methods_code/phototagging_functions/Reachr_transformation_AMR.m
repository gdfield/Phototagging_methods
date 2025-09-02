function [coeff, cluster_data_avg, SN_data] = Reachr_transformation_AMR(data, varargin)

%'Reachr_transformation' writen by Ergi Spiro; edited by AMR. Now takes in
%typical data structure with added flash_type and trigtimes (see ....).
%Only takes in one data structure compared to 'Reachr_transformation'. 
    
% arguments:    data - datarun structure 

% optional fields with defaults:
%               signal_threshold - duration of signal from flash onset (seconds): default 0.1
%               noise_start      - start time of noise interval (seconds) : default 1.9
%               noise_stop       - end time of noise interval (seconds) : default 2.9
%               flash_type       - cell array to characterize experimental settings 
%               is_save          - boolean, to save plots: default True

% outputs:      coeff
%               score
%               cluster_data_avg
%               ReMu_cells (outdated)
%               SN_data

    global analysis_path
    

    p = inputParser;
    p.addParameter('signal_threshold', 0.1);
    p.addParameter('noise_start', 1.9);
    p.addParameter('noise_stop', 2.9);
    p.addParameter('flash_type', {'10ms-Set1-drug',...
        '10ms-Set2-drug',...
        '10ms-Set3-drug',...
        '10ms-Set4-drug',...
        '30ms-Set3-drug',...
        '30ms-Set4-drug',...    
        '50ms-Set4-drug',...
        '100ms-Set4-drug',...
        '200ms-Set4-drug'})
    p.addParameter('is_save', true)
    

    args = varargin;
    p.parse(args{:});
    params = p.Results;

    signal_threshold = params.signal_threshold;
    noise_start = params.noise_start;
    noise_stop = params.noise_stop;
    flash_type = params.flash_type;
    is_save = params.is_save;

    if is_save
        % Here First create a folder to store the figures for a dataset
        folderName = [rat, '_figures'];
        
        % Combine the folder name and path
        ratFolderPath = fullfile(analysis_path, folderName);
        
        disp(ratFolderPath)
        % Check if the folder already exists
        if exist(ratFolderPath, 'dir') == 0
            % Folder doesn't exist, so create it
            mkdir(ratFolderPath);
            disp(['Folder created: ' ratFolderPath]);
            addpath(genpath(ratFolderPath))
        else
            % Folder already exists
            disp(['Folder already exists: ' ratFolderPath]);
        end
    end
    

        
% GET SN vectors for all cells  
    
    num_neurons = length(data.spikes);
    num_trigs = length(data.trigtimes);
    spike_times = data.spikes;
    trigtimes = data.trigtimes;
    
    SN_data = struct(matlab.lang.makeValidName(flash_type{1}), [], ...
        matlab.lang.makeValidName(flash_type{2}), [], ...
        matlab.lang.makeValidName(flash_type{3}), [], ...
        matlab.lang.makeValidName(flash_type{4}), [], ...
        matlab.lang.makeValidName(flash_type{5}), [], ...
        matlab.lang.makeValidName(flash_type{6}), [], ...
        matlab.lang.makeValidName(flash_type{7}), [], ...
        matlab.lang.makeValidName(flash_type{8}),[], ...
        matlab.lang.makeValidName(flash_type{9}), []); %, ...
    
    
    SN_fields = fieldnames(SN_data);
    for i = 1:length(SN_fields)
        if ~isempty(trigtimes{i})
            num_trials = length(trigtimes{i});
            trig_raster_SN = zeros([num_trials, num_neurons]);
            for j = 1:num_neurons
                if isfield(SN_data, SN_fields{i})
                    neuro_raster = get_raster(spike_times{j}, trigtimes{i},'plot',false);
                    neuro_SN = get_SN_vector(neuro_raster, signal_threshold, noise_start, noise_stop);
                    trig_raster_SN(:,j) = neuro_SN;
                end
            SN_data.(SN_fields{i}).SN_vector = trig_raster_SN;
            end
        else
        end
    end
    

    SN_data.cell_ids = 1:num_neurons;

    % Call updated subset of SN_fields 
    SN_fields = fieldnames(SN_data);
    % Take average of all trials, represent cell by average SN x settings
    cluster_data_avg = zeros(length(SN_data.cell_ids),length(SN_fields)-1);
    
    for i = 1:length(SN_fields)-1
        test_cluster_data = SN_data.(SN_fields{i}).SN_vector';
        cluster_data_avg(:,i) = mean(test_cluster_data, 2);

    end


    [coeff,score,latent,tsquared,explained] = pca(cluster_data_avg);

end