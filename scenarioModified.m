function params = scenarioModified(params)
%SCENARIOMODIFIED  Interference Region PPP scenario - MODIFIED case (factor = 2.0).
%
%   Identical to scenarioBaseline except for the interference-region
%   factor, which is increased from 1.5 to 2.0. A larger factor enlarges
%   the region around the region of interest in which interfering base
%   stations are placed, reducing artificial border effects.
%
%   Usage (from the simulator root folder):
%       result = simulate(@scenarioModified, parameters.setting.SimulationType.local);
%
%   See also scenarioBaseline, runInterferenceRegionStudy.

    % Start from the simulator's Interference Region PPP scenario
    params = scenarios.interferenceRegionPPP(params);

    % Simulation length used in the report
    params.time.numberOfChunks = 1;
    params.time.slotsPerChunk  = 20;

    % Controlled parameter: modified value
    params.regionOfInterest.interferenceRegionFactor = 2.0;
end
