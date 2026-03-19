clear all; close all; clc;

% NOTE:
% - At HIGH frequencies: the active region is concentrated near the feed point (origin).
%   Although a progressive current wave excites the antenna surface, it attenuates
%   (radiates its energy) before reaching the outer end. Therefore no reflection occurs,
%   and the antenna behaves as if it were infinite (frequency-independent).
% - At LOW frequencies: the active region extends outward, closer to the outer boundary.
%   The progressive current wave is not attenuated enough before reaching the truncation,
%   so it is reflected back. This reflection creates standing waves (resonances),
%   causing rapid impedance variations. A fine frequency sampling is needed to capture
%   these resonances.

c               = 3e8;                  % --- Speed of light [m/s]

% --- Spiral geometry
psi             = 79 * pi / 180;        % --- Angle between tangent and radial vectors [rad] (typical 70-80°)
a               = 1 / tan(psi);         % --- Growth rate (exponential)
Ri              = 3e-3;                 % --- Inner radius [m] (3 mm) – determines the highest frequency
Ro              = 114e-3;               % --- Outer radius [m] (114 mm) – determines the lowest frequency

fminAnalysis1   = 0.3e9;          
fmaxAnalysis1   = 1e9;    
Nfreq1          = 25;                   % --- Finer sampling to catch resonances

fminAnalysis2   = 1e9;    
fmaxAnalysis2   = 5e9;    
Nfreq2          = 15;                   % –-- Coarser sampling

freq1           = linspace(fminAnalysis1, fmaxAnalysis1, Nfreq1);
freq2           = linspace(fminAnalysis2, fmaxAnalysis2, Nfreq2);
freq            = unique([freq1, freq2]);  

%% Create and Display the Antenna
sp              = spiralEquiangular('GrowthRate', a, 'InnerRadius', Ri, 'OuterRadius', Ro);
SpiralFig       = figure('Name', 'Antenna Geometry');
show(sp)
title(sprintf('Equiangular Spiral Antenna (\\psi = %d°, a = %.2f)', round(psi*180/pi), a));

%% Input Impedance Analysis
SpiralImpFig    = figure('Name', 'Impedance vs Frequency');
impedance(sp, freq);
legend show;
title('Input Impedance of Equiangular Spiral Antenna');

%% Broadside Directivity Analysis
SpiralDVarFig   = figure('Name', 'Directivity vs Frequency');
D               = zeros(1, length(freq));

for p = 1 : length(freq)
    % pattern(antenna, frequency, azimuth, elevation)
    % azimuth=0, elevation=90 corresponds to broadside (perpendicular to antenna plane)
    D(p) = pattern(sp, freq(p), 0, 90);
end

f_eng = freq / 1e9;
plot(f_eng, D, 'bo-', 'LineWidth', 1.5, 'MarkerFaceColor', 'b');
grid on;
xlim([f_eng(1) f_eng(end)]);
ylim([0 max(8, max(D)+1)]);
xlabel('Frequency (GHz)');
ylabel('Directivity (dBi)');
title('Broadside Directivity vs Frequency');

%% Visualize Radiation Pattern at Some Frequencies
freq_sample     = [1e9, 2.5e9, 5e9];
az              = 0;       
el              = -180:1:180;
th              = 0:1:360;

patternData     = zeros(length(freq_sample), length(el));

for i = 1:length(freq_sample)
    % --- pattern returns directivity in dBi (by default)
    [D, ~, ~]   = pattern(sp, freq_sample(i), az, el);
    patternData(i, :) = 10.^(D / 10);
end

figure('Name', 'Broadside Cut - Polar');
polarplot(th * pi / 180, patternData(1,:), 'b-', 'LineWidth', 2); hold on;
polarplot(th * pi / 180, patternData(2,:), 'r--', 'LineWidth', 2);
polarplot(th * pi / 180, patternData(3,:), 'k.', 'LineWidth', 2);

%% Axial Ratio
figure('Name', 'Axial Ratio');
ar              = axialRatio(sp, freq, 0, 90);
plot(f_eng, 10.^(ar / 10), 'bo-', 'LineWidth', 1.5, 'MarkerFaceColor', 'b');
axis([f_eng(1) f_eng(end) 0 2])
xlabel('Frequency (GHz)');
ylabel('Axial Ratio (Linear Scale)');
title('Axial Ratio vs Frequency');

