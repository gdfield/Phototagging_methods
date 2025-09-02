function matrix = get_SN_vector(raster, signal_threshold, noise_start, noise_stop)


% get the signal - noise vector from the raster
%
% arguments:    raster - cell array structure: (i.e output of get_raster function)
%               signal_threshold - float: indicating time from flash onset ReaChR signal is expected to be contained/isolated
%               noise_start - float: time from flash onset that only baseline response is expected to start
%               noise_stop - float: time from flash onset (> noise_start)

% output:       matrix - contains the SN vector

    size_raster = size(raster);
    matrix = zeros(size_raster);
    size_raster = size_raster(1);
    noise_bin = noise_stop - noise_start;
    num_noise_bins = noise_bin / signal_threshold;
    for i = 1:size_raster
        sum_signal = length(raster{i}(raster{i} < signal_threshold));
        sum_noise = length(raster{i}(raster{i} > noise_start & raster{i} < noise_stop)) / num_noise_bins;
        matrix(i) = sum_signal - sum_noise;
    end
    % This ReLu coming before the trial averaging is biasing for
    % ("time-locked" cells?)
    % Comment out for now
    %%% matrix(matrix < 0) = 0;
end