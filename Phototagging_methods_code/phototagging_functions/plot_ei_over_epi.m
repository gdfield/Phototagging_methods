
function plot_ei_over_epi(data, cid, im2, tform, varargin)

% map cells over epi image
% usage: plot_ei_over_epi(data,reachr_id,im2,tform, opt)
%
% arguments:    data - datarun structure 
%               cid - id for plotting
%               epi_image - array-GFP image
%               tform - transformation matrix (LOOK UP get_electrode_positions)
                
% optional fields with defaults:
%   cutoff         0.04       cutoff for the ei
%   ei_color       [1,0,0]    color of the ei, defult is red

p = inputParser;
p.addParamValue('cutoff', 0.04);
p.addParamValue('ei_color', [1,0,0]);
p.addParamValue('plotEIlabel', false);
p.addParamValue('electrodeLABELS', {});


p.parse(varargin{:});
params = p.Results;


    cind = get_cell_indices(data,cid); 
    ei = data.ei.eis{cind};
    
%    % map ei, axon fits to the epi-image 
%     eiAmps = max(ei,[],2) - min(ei,[],2);
%     [axon_x, axon_y, p, soma_x, soma_y, ~, ~] = weighted_axon_poly_reg(eiAmps,'ei_thresh',10);
%     axon = [axon_x' axon_y']; 
%     com_loc = get_ei_com_SR(data.ei.eis{cind}, data.ei.position); 
%     [axon_x_map2epiimg, axon_y_map2epiimg] = transformPointsInverse(tform, axon_x, axon_y); 
%     [soma_x_map2epiimg, soma_y_map2epiimg] = transformPointsInverse(tform, soma_x, soma_y); 
%     [COM_x_map2epiimg, COM_y_map2epiimg] = transformPointsInverse(tform, com_loc(1), com_loc(2)); 
    %
    [elec_pos_x_map2epiimg,elec_pos_y_map2epiimg] = transformPointsInverse(tform, data.ei.position(:,1), data.ei.position(:,2)); 
    
    %plot all together
    imshow(im2,[prctile(im2(:),0.01) prctile(im2(:),90)]); hold on;   
    %plot(axon_x_map2epiimg, axon_y_map2epiimg,'-r','linewidth',1); 
    plot(elec_pos_x_map2epiimg, elec_pos_y_map2epiimg,'.k'); hold on;  
    plot_ei_(ei, [elec_pos_x_map2epiimg elec_pos_y_map2epiimg],0,'cutoff',params.cutoff,'alpha',0.2,...
        'pos_color',params.ei_color,'neg_color',params.ei_color,'scale',4,'pretty_axes',false,...
        'label',params.plotEIlabel,'labels',params.electrodeLABELS); hold on;
    title(sprintf('Cell ID: %d',cid));  
    
    
end


%p.addParamValue('labels', {});
