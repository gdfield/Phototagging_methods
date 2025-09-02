function plot_ReaChR_raster(data, reachr_id, trigtimes, flash_type, trigS_R, trigS_P, varargin)


% subplot of ReaChR response rasters 
%
% arguments:    data - datarun structure 
%               reachr_id - id's for plotting
%               trigtimes - triger times for the different trig sets
%               trigS_R - trig set for ReaCHR stimulation
%               trigS_P - trig set for photoreceptor stimulation
                
% optional fields with defaults:
%   offset          0.1       offset for ReaChR stimulation; defult 0.1 s
%   xlim            0.6       the max time for plots; defult 0.6 s




p = inputParser;
p.addParamValue('offset', 0.1);
p.addParamValue('xlim', 0.6);


p.parse(varargin{:});
params = p.Results;


i = get_cell_indices(data, reachr_id);
spike_times = data.spikes{i};

    
k=1;
  
for trig_set = trigS_R;
    raster = get_raster(spike_times, trigtimes{trig_set}-params.offset, 'plot',false);
    ax1=subplot(3,4,k); %set subplot size 
      for rt=1:length(raster)   
            plot(raster{rt}, rt.*ones(1,length(raster{rt})),'.','markersize',2,'color','b'); hold on;
      end
       title(flash_type{trig_set})
       yl= get(gca,'ylim'); 
       plot([params.offset params.offset], [0 yl(2)],'-k'); set(ax1,'xlim',[0 params.xlim]); hold on
       k=k+1;
       ylim([0,16])
    end
    hold on;
    
    
    for trig_set = trigS_P;
    raster = get_raster(spike_times, trigtimes{trig_set}-params.offset, 'plot',false);
    ax1=subplot(3,4,k); %set subplot size 
      for rt=1:length(raster)   
            plot(raster{rt}, rt.*ones(1,length(raster{rt})),'.','markersize',2,'color','k'); hold on;
      end
       title(flash_type{trig_set})
       yl= get(gca,'ylim'); 
       plot([params.offset params.offset], [0 yl(2)],'-k'); set(ax1,'xlim',[0 params.xlim]); hold on
       k=k+1;
       ylim([0,16])
    end
    
sgtitle(sprintf('Cell ID: %d',reachr_id));  


    

end