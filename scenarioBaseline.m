function params = scenarioBaseline(params)
%SCENARIOBASELINE  Interference Region PPP scenario - BASELINE case (factor = 1.5).
%
%   Loads the Interference Region PPP scenario that ships with the
%   Vienna 5G System Level Simulator and sets only the parameter studied
%   in this project. Everything else stays at the scenario's own settings:
%
%     - 1 chunk x 20 slots
%     - 1000 m x 1000 m x 100 m region of interest
%     - PPP macro base stations (7e-6 BS/m^2) and users (80e-6 UE/m^2)
%     - 40 W BS / 1 W UE transmit power, 1 x 1 antennas
%     - LTE downlink transmission mode index 4
%
%   Usage (from the simulator root folder):
%       result = simulate(@scenarioBaseline, parameters.setting.SimulationType.local);
%
%   See also scenarioModified, runInterferenceRegionStudy.

    % Start from the simulator's Interference Region PPP scenario
    params = scenarios.interferenceRegionPPP(params);

    % Simulation length used in the report
    params.time.numberOfChunks = 1;
    params.time.slotsPerChunk  = 20;

    % Controlled parameter: size of the interference region around the
    % region of interest (baseline value)
    params.regionOfInterest.interferenceRegionFactor = 1.5;
end
