%% Reflector‑Backed Equiangular Spiral Antenna – Educational Script
% This script analyses an equiangular (log‑spiral) antenna backed by an
%  infinite or finite square reflector, as described in:
%   H. Nakano et al., "Low‑Profile Equiangular Spiral Antenna Backed by
%   an EBG Reflector," IEEE Trans. Antennas Propag., vol.57, no.5, 2009.
% The design frequency band is 4‑9 GHz. The analysis also shows the effect
% of an infinite reflector and compares the results with the free‑space
% spiral.

clear; close all; clc;

c                   = 3e8;          % --- Light speed

fmin                = 4e9;          
fmax                = 9e9;
lambdamin           = c / fmax;
lambdamax           = c / fmin;

% --- Spiral geometry
a                   = 0.35;         % --- Growth rate
R_in                = 0.00197;      % --- Inner radius [m]
R_out               = 0.0568;       % --- Outer radius [m]

% --- Reflector dimensions (finite square)
gndL                = 167e-3;       % --- Ground plane length [m]
gndW                = 167e-3;       % --- Ground plane width  [m]
spacing             = 7e-3;         % --- Distance between spiral and reflector [m]

fmin_analysis       = 3e9;
fmax_analysis       = 10e9;
Nfreq               = 31; 
freq                = linspace(fmin_analysis, fmax_analysis, Nfreq);

%% Create the equiangular spiral antenna (free space)
sp                  = spiralEquiangular;
sp.GrowthRate       = a;
sp.InnerRadius      = R_in;
sp.OuterRadius      = R_out;

figure;
show(sp)
title('Equiangular Spiral Antenna (Free Space)');

%% Add an infinite reflector
rf_inf              = reflector;
rf_inf.GroundPlaneLength = inf;          % infinite in x‑direction
rf_inf.GroundPlaneWidth  = inf;          % infinite in y‑direction
rf_inf.Exciter      = sp;
rf_inf.Spacing      = spacing;

figure;
show(rf_inf)
title('Spiral with Infinite Reflector');

%% Impedance analysis: free‑space spiral vs. infinite reflector
figure;
impedance(sp, freq);                      % smooth impedance expected
title('Free‑Space Spiral – Input Impedance');

figure;
impedance(rf_inf, freq);                   % resonances appear due to reflector
title('Spiral with Infinite Reflector – Input Impedance');

%% Switch to a finite reflector (realistic size)
rf_fin              = rf_inf;
rf_fin.GroundPlaneLength = gndL;
rf_fin.GroundPlaneWidth  = gndW;

figure;
show(rf_fin)
title('Spiral with Finite Reflector (167×167 mm)');

%% Mesh the structure independently for accuracy
% The maximum edge length is chosen to be a fraction of the smallest
% wavelength (for the spiral) and of the largest wavelength (for the
% reflector). This ensures accurate current modelling.
edgeLengthSpiral    = lambdamin / 15;      % about 2 mm at 10 GHz
edgeLengthReflector = lambdamax / 10;      % about 8 mm at 3 GHz

% Apply the mesh settings
mesh(rf_fin.Exciter, 'MaxEdgeLength', edgeLengthSpiral);
mesh(rf_fin,         'MaxEdgeLength', edgeLengthReflector);

%% Impedance analysis with finite reflector
figure;
impedance(rf_fin, freq);
title('Spiral with Finite Reflector – Input Impedance (dense sweep)');

%% Surface current distribution
frequencies_to_plot = [4e9, 6.5e9, 9e9];
for f = frequencies_to_plot
    figure;
    current(rf_fin, f);
    view(0, 90);                         % top view
    title(sprintf('Surface Current at %.1f GHz', f/1e9));
    % Note: use the colorbar interactively to adjust the dynamic range
    % Right‑click on colorbar -> Interactive Colormap Shift.
    fprintf('Current plot at %.1f GHz. Adjust color scale to see details.\n', f/1e9);
end

%% Axial ratio (circular polarisation quality)
AR_spiral    = zeros(size(freq));
AR_reflector = zeros(size(freq));
fprintf('Calculating axial ratio over %d frequency points...\n', Nfreq);
for i = 1:Nfreq
    AR_spiral(i)    = axialRatio(sp,      freq(i), 0, 90);
    AR_reflector(i) = axialRatio(rf_fin,  freq(i), 0, 90);
end

figure;
plot(freq/1e9, 10.^(AR_spiral / 10), 'b', 'LineWidth', 2); hold on;
plot(freq/1e9, 10.^(AR_reflector / 10), 'm', 'LineWidth', 2);
grid on;
xlabel('Frequency (GHz)'); ylabel('Axial Ratio (dB)');
title('Broadside Axial Ratio');
legend('Free‑space spiral', 'With finite reflector', 'Location','northwest');
ylim([0 20]);

%% Radiation pattern examples (optional, for insight)
% Show 3D pattern at centre frequency (6.5 GHz) and at band edges.
for f = frequencies_to_plot
    figure;
    pattern(rf_fin, f);
    title(sprintf('3D Radiation Pattern at %.1f GHz', f/1e9));
end
