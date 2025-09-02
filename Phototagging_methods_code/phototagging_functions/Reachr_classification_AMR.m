function [classification, PC1,reachr_cell_idx] = Reachr_classification_AMR(SN_data, cluster_data_avg, rat, coeff, other_PCs, varargin)

%'Reachr_classification' writen by Ergi Spiro; edited by AMR.Only takes in one data structure compared to 'Reachr_classification'. 

% arguments:    SN_data - Signal-Noise Vectors; see Reachr_transformation_AMR
%               cluster_data_avg - see Reachr_transformation_AMR
%               rat - rat number
%               coeff - see Reachr_transformation_AMR
%               other_PCs - [] 


% optional fields with defaults:
%               nonreachr_percentile - 
%               numBins      
%               is_log       
%               is_projection       
%               Robust_Flag  

% outputs:      classification
%               PC1
%               reachr_cells

    p = inputParser;
    p.addParameter('nonreachr_percentile', 90) %only for method 1
    p.addParameter('numBins', 200)
    p.addParameter('is_log', false)
    p.addParameter('is_projection', false)
    p.addParameter('Robust_Flag', 2)
    p.addParameter('y_lim', 200)
    args = varargin;
    p.parse(args{:});
    params = p.Results;

    nonreachr_percentile = params.nonreachr_percentile;
    numBins = params.numBins;
    is_log = params.is_log;
    is_projection = params.is_projection;
    Robust_Flag = params.Robust_Flag;

    % Include when taking variance of bottom x% of data
    if is_projection
        PC1 = cluster_data_avg * coeff;
        PC1 = PC1(:,1);
    else
        %PC1 = score(:,1);
        PC1 = cluster_data_avg * coeff;
        PC1 = PC1(:,1);
    end
  
    merged_PC = [PC1; other_PCs];
    prctilex = prctile(merged_PC, nonreachr_percentile); 
    non_R_PC1pool = merged_PC(merged_PC <= prctilex);

    % Assuming the non reachr signal strength is normally distributed
    % Robust_Flag = 0
    if Robust_Flag == 0 % Current method of some % non-reachr
        center = mean(non_R_PC1pool);
        sigma = sqrt(var(non_R_PC1pool));
    elseif Robust_Flag == 1 % Median as center, Median Absolute Deviation as std
        center = median(merged_PC);
        sigma = 1.4826 * mad(merged_PC, 1);
    elseif Robust_Flag == 2 % Median as center FAST-MCD as variance
        [variance,center] = robustcov(merged_PC);
        sigma = sqrt(variance);
    end

    reachr_threshold = center + (4 * sigma);
    disp([rat, ' mean = ', num2str(center)])
    disp([rat, ' standard dev = ', num2str(sigma)])
    disp([rat, ' reachr threshold: ', num2str(reachr_threshold)])
    disp(['min PC1 = ', num2str(min(PC1))])
    disp(['max PC1 = ', num2str(max(PC1))])

    %Choose log vs non log
    if is_log
        log_pd = fitdist(non_R_PC1pool,'Lognormal');
        pd = fitdist(log(non_R_PC1pool),'Normal');
        % Find the pdf that spans the disribution
        x_pdf = linspace(-4.9485, 3.3731, 25000);
        y_pdf = pdf(pd,x_pdf);
        
       % Plot
        figure
        hold on
        [counts, edges] = histcounts(log(PC1), numBins);
        histogram(log(PC1), numBins)%, 'Normalization','pdf')
        bin_edges = edges;  % Replace with the edges of your histogram bins
        bin_counts = counts;  % Replace with the counts of your histogram bins
        bin_widths = diff(bin_edges);  % Calculate the widths of each histogram bin
        
       % Calculate the scaling factor
        scaling_factor = sum(bin_counts) * bin_widths(1);  % Adjust for bin width if necessary
        line(x_pdf,y_pdf * scaling_factor,'LineWidth',2)
        %xlim([min(log(PC1)), max(log(PC1))])
        xlim([ -4.9485, 3.3731])
        log_thres = log(log_pd.std*5 + log_pd.mean);
        line([log_thres, log_thres], ylim, 'Color', 'b', 'LineStyle', '--', 'LineWidth', 2)
        title([rat,' log(PC1) distribution'])
        xlabel('log PC1 loadings')
        ylabel('counts')
        hold off


       % Scale the Gaussian to set the maximum height at the mode of the histogram
        scalingFactor = 1 / lognpdf(modeValue, center, sigma);
        scaled_y = y * scalingFactor;

       % Plot the Gaussian on top of the histogram
        hold on;
        plot(log(x), log(scaled_y), 'r', 'LineWidth', 2);
        %plot(x, z, 'g', 'LineWidth', .5);
        line([log(reachr_threshold), log(reachr_threshold)], ylim, 'Color', 'b', 'LineStyle', '--', 'LineWidth', 2);
        xlim([log(min(PC1)), log(max(PC1))]);

    else    
        figure;
        histogram(PC1, numBins)%, 'Normalization', 'pdf','EdgeColor', 'magenta', 'EdgeAlpha', 0.5)
        x = linspace(min(PC1), 6*sigma, 1000);
        y = normpdf(x, center, sigma);
        % Define the desired peak value and the corresponding x-value
        [counts, edges] = histcounts(non_R_PC1pool, numBins);%, 'Normalization', 'pdf');
        bin_edges = edges;  % Replace with the edges of your histogram bins
        bin_counts = counts;  % Replace with the counts of your histogram bins
        bin_widths = diff(bin_edges);  % Calculate the widths of each histogram bin
        
        % Calculate the scaling factor %%% Change scaling factor
        if strcmp(rat, 'R23_11')
            scaling_factor = (4) * sum(bin_counts) / sum(y .* bin_widths(1));  % Adjust for bin width if necessary
        else
            scaling_factor = (2.7/6) * sum(bin_counts) / sum(y .* bin_widths(1));
        end
        % Scale the Gaussian to set the maximum height at the mode of the histogram
        scaled_y = y * scaling_factor;
        % Plot the Gaussian on top of the histogram
        hold on;
        plot(x, scaled_y, 'r', 'LineWidth', 2);
        %plot(x, z, 'g', 'LineWidth', .5);
        ylim([0,params.y_lim]) % For same axis comparison
        line([reachr_threshold, reachr_threshold], ylim, 'Color', 'b', 'LineStyle', '--', 'LineWidth', 2);
        %xlim([min(PC1), max(PC1)]);    % change x-axis
        xlabel('Projections onto Principle Component 1', 'FontSize', 12);
        ylabel('Counts', 'FontSize', 12);
        
        title(strrep(sprintf('Distribution of PC 1 Projections for %s', rat), '_', '-'), 'FontSize', 14);
        %disp(sum(PC1 > reachr_threshold))
        % Legend
        legend({'PC1 Projections', 'Non-Reachr Gaussian Fit', '4 SD Threshold'}, 'Location', 'Best', 'FontSize', 10);
        
        % Adjust other plot properties as needed
        set(gca, 'FontSize', 12); % Set font size for axes
        box off; % Turn off the box around the plot
        grid off; % Turn off the grid
        hold off
    end


    possible_candidates = SN_data.cell_ids;
    reachr_cell_idx = possible_candidates(PC1 > reachr_threshold);
    non_reachr_cells = SN_data.cell_ids(~ismember(SN_data.cell_ids, reachr_cell_idx));
    ind_random_non_reachr = randi(length(non_reachr_cells));

    classification = ismember(SN_data.cell_ids, reachr_cell_idx);


end