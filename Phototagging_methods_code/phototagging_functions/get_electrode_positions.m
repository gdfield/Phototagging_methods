function tform = get_electrode_positions(datarun,epi_image)

% get transormation matrix from fgp_array image to matlab electrode
% locations 
% usage: tform = get_electrode_positions(datarun,epi_image)
%
% arguments:    datarun - datarun structure 
%               epi_image - array_GFP image
%
% outputs:       tform - transformation matrix associating array image 
%                        with matlab electrode positions

im2 = imread(epi_image); 
im22 = rgb2gray(im2); 
elec_pos = datarun.ei.position; 
labeltext = cell(1,length(elec_pos));

for ee=1:length(elec_pos)
    labeltext{ee} = num2str(ee);
end    
ref_elecs = [249 392 129 512]; 

clx = {'r','b','m','c'}; 
figure; 
plot(elec_pos(:,1),elec_pos(:,2),'.k');  hold on;
for ic=1:length(ref_elecs)
    plot(elec_pos(ref_elecs(ic),1), elec_pos(ref_elecs(ic),2),'o','color',clx{ic},'linewidth',3); hold on; 
    set(gca,'View',[90 90]);
end
legend_curate({'249','392','129','512'},'lineshow',false,'markershow',false,'text_color',{'r','b','m','c'},'Location','eastoutside')
drawnow;

% get transformation matrix 
fixedPoints = [elec_pos(ref_elecs(1),:); elec_pos(ref_elecs(2),:); ...
    elec_pos(ref_elecs(3),:); elec_pos(ref_elecs(4),:)]; 

if ~exist('x_','var') ||  ~exist('y_','var') 
    figure;
    imshow(im22, [prctile(im22(:),0.01) prctile(im22(:),90)]); hold on; 
    %imcontrast; 
    [x_,y_] = deal(zeros(4,1));
    for i=1:4
        title(sprintf('Select point for electrode %d',ref_elecs(i)),'FontSize',14);  
        [x_(i),y_(i)] = ginput(1);
        plot(x_(i),y_(i),'.r','markersize',10); hold on; 
    end
end

movingPoints = [x_ y_];
tform = fitgeotrans(movingPoints,fixedPoints,'affine');

% transform positions of electrodes 
[elec_pos_x_tformed, elec_pos_y_tformed] = transformPointsInverse(tform, elec_pos(:,1), elec_pos(:,2));

figure;
imshow(im2); hold on; 
for ee=1:length(labeltext)
    text(elec_pos_x_tformed(ee),elec_pos_y_tformed(ee),labeltext{ee},'color', 'r','FontSize',10,...
            'HorizontalAlignment','Center','VerticalAlignment','Bottom');
end
