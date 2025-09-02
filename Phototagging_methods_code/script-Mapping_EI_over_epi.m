%% load relevant code base paths

addpath(genpath('.../phototagging_functions/')); %path to matlab/code/lab folder 

%% load data

load('.../testdatarun.mat')

%% Import epi image 

epi_image = '...test_array_image.jpg'; 
im2 = imread(epi_image); 

%% Get a matrix (tform) for electrode locations on the epi image

% Two figures will pop up when the code below is executed.
% Figure 1 will be the key for corner electrode numbers.
% Figure 2 will be epi image of the array.
% At the top of Figure 2 there will be a prompt for selecting a specific electrode.
% Using the key in Figure 1, select the electrode in Figure 2.
% Continue until all 4 corners have been selected.
% Then a Figure 3 will pop up that will display the number for each electrode on the array.
% The resulting tform is used for plotting cell EIs over the epi.

tform = get_electrode_positions(datarun,epi_image); 
  
%% plot EI over the array and waveforms for selected electrodes

%set ID and electrodes to plot
id_to_plot = [697];
electr_to_plot = [359, 84, 366];



idx = get_cell_indices(datarun, id_to_plot); %get cell indice
all_waveforms = datarun.ei.eis{idx}; % get waveforms

electrode_label = cell(1, 512);
for ee = 1:512
    if ismember(ee, electr_to_plot)
        electrode_label{ee} = mat2str(ee);
    else
        electrode_label{ee} = '';
    end
end


figure;
subplot (3,2,[1,3,5])
plot_ei_over_epi(datarun,id_to_plot,im2,tform,'cutoff',0.03, 'plotEIlabel', 'true','electrodeLABELS',electrode_label); hold on


for ii = 1: length(electr_to_plot)
    subplot(3,2,ii+ii)
    plot(all_waveforms(electr_to_plot(ii),:)); hold on;
    title(mat2str(electr_to_plot(ii)))
    xlim([0,70]);
end
    sgtitle(mat2str(id_to_plot))


