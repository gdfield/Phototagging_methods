function plot_ReaChR_PSTH(data, reachr_id, trigtimes, flash_type, trigS_R, trigS_P, varargin)


% subplot of ReaChR response PSTH
%
% arguments:    data - datarun structure 
%               reachr_id - id's for plotting
%               trigtimes - triger times for the different trig sets
%               trigS_R - trig set for ReaCHR stimulation
%               trigS_P - trig set for photoreceptor stimulation
                
% optional fields with defaults:
%   dt             0.005      bins for PSTH; defult is 5 ms
%   offset          0.1       offset for ReaChR stimulation; defult 0.1 s
%   xlim            0.6       the max time for plots; defult 0.6 s


p = inputParser;
p.addParamValue('dt', 0.01);
p.addParamValue('offset', 0.1);
p.addParamValue('xlim', 0.6);
p.addParamValue('ylim', 100);
p.parse(varargin{:});
params = p.Results;


i = get_cell_indices(data, reachr_id);
spike_times = data.spikes{i}; 
k=1;
  
    for trig_set = trigS_R;
       ax1=subplot(3,4,k); %set subplot size 
       get_psth(spike_times, trigtimes{trig_set}-params.offset, 'stop',params.xlim,'bin_size',params.dt,'foa',-1,'hist_color','b');hold on
       title(flash_type{trig_set})
       yl= get(gca,'ylim'); 
       ylim([0,params.ylim])
       plot([params.offset params.offset], [0 yl(2)],'-k'); set(ax1,'xlim',[0 params.xlim]); hold on
       k=k+1;
    end
    hold on;
    
    
    for trig_set = trigS_P;
       ax1=subplot(3,4,k); %set subplot size 
       get_psth(spike_times, trigtimes{trig_set}-params.offset, 'stop',params.xlim,'bin_size',params.dt,'foa',-1,'hist_color','k'); hold on
       title(flash_type{trig_set})
       yl= get(gca,'ylim'); 
       plot([params.offset params.offset], [0 yl(2)],'-k'); set(ax1,'xlim',[0 params.xlim]); hold on
       ylim([0,params.ylim])
       k=k+1;
    end
    
sgtitle(sprintf('Cell ID: %d',reachr_id));  

   
end