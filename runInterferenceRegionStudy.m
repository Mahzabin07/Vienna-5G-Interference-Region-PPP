%% ========================================================================
%  Interference Region PPP study - Vienna 5G System Level Simulator
%  Baseline (interference-region factor 1.5) vs modified (factor 2.0)
% =========================================================================
%  EEE 4854 - Cellular Communication Lab, IUT
%
%  REQUIREMENTS
%    - MATLAB
%    - Vienna 5G System Level Simulator (TU Wien, free academic licence):
%      https://www.tuwien.at/etit/tc/vienna-simulators/vienna-5g-simulators/
%
%  HOW TO RUN
%    1. Copy runInterferenceRegionStudy.m, scenarioBaseline.m and
%       scenarioModified.m into the simulator's root folder (the folder
%       that contains simulate.m).
%    2. Make that folder the current folder in MATLAB.
%    3. Type:  runInterferenceRegionStudy
%
%  WHAT IT DOES
%    - Runs the baseline and the modified case one after the other
%    - Prints the run time of each case
%    - Opens all result plots (geometry, throughput, SINR, effective SINR,
%      BLER) with result.showAllPlots
%    - Saves every figure as a PNG in ./results_<case>/
%    - Prints a user-throughput summary (users, min, max, mean)
%
%  NOTE: Base stations and users are placed randomly (PPP), so every run
%  produces a different network and slightly different numbers.
% =========================================================================

clear; close all; clc;

cases = {
    @scenarioBaseline, 'baseline', 'Baseline (factor 1.5)'
    @scenarioModified, 'modified', 'Modified (factor 2.0)'
};
nCases  = size(cases, 1);
results = cell(1, nCases);

%% ---------------------------- Run both cases ----------------------------
for k = 1:nCases
    fprintf('\n==================== %s ====================\n', cases{k, 3});

    tStart = tic;
    results{k} = simulate(cases{k, 1}, parameters.setting.SimulationType.local);
    fprintf('Elapsed time: %.2f s\n', toc(tStart));

    % Show all plots produced by the simulator
    close all;
    results{k}.showAllPlots;
    drawnow;

    % Save every open figure as PNG
    outDir = fullfile(pwd, ['results_' cases{k, 2}]);
    if ~exist(outDir, 'dir'), mkdir(outDir); end
    figs = findall(groot, 'Type', 'figure');
    for f = 1:numel(figs)
        name = get(figs(f), 'Name');
        if isempty(name)
            name = sprintf('figure_%d', get(figs(f), 'Number'));
        end
        name = regexprep(name, '[^\w-]', '_');
        saveas(figs(f), fullfile(outDir, [name '.png']));
    end
    fprintf('Saved %d figure(s) to %s\n', numel(figs), outDir);
end

%% ---------------------- Throughput summary table ------------------------
fprintf('\n%-24s %8s %12s %12s %12s\n', 'Case', 'Users', 'Min (Mbps)', 'Max (Mbps)', 'Mean (Mbps)');
fprintf('%s\n', repmat('-', 1, 72));
for k = 1:nCases
    try
        tp     = results{k}.userThroughputMBitPerSec.DL;   % users x time
        tpUser = mean(tp, 2, 'omitnan');                    % average per user
        tpUser = tpUser(~isnan(tpUser));
        fprintf('%-24s %8d %12.4f %12.4f %12.4f\n', cases{k, 3}, numel(tpUser), ...
                min(tpUser), max(tpUser), mean(tpUser));
    catch err
        fprintf('%-24s  (throughput field not found: %s)\n', cases{k, 3}, err.message);
    end
end

fprintf(['\nFor SINR and BLER values, inspect the result object, e.g.\n' ...
         '    properties(results{1})\n' ...
         'or read the values directly from the plots.\n']);

%% Keep both result objects in the workspace for further analysis
resultBaseline = results{1};
resultModified = results{2};
