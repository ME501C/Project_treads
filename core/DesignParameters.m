function params = DesignParameters()
% design params for footbridge analysis

params = struct();

% loads and safety factors
params.P_prime = 500;           % lb/in
params.safety_factor = 4;
params.actual_load = 125;       % lb

% geometry
params.L = 25;                  % tread length (in)
params.b_default = 4;
params.b_variations = [3, 4, 6];

% deflection limit
params.delta_max = 0.75;        % inches

% bridge span
params.bridge_span = 60;        % feet
params.bridge_span_inches = 60 * 12;

% weight penalty stuff
params.weight_limit_per_inch = 2.0;  % lb/in
params.penalty_rate = 0.50;          % $/lb

% processing cost factors for different section types
params.processing_cost_factors = [0, 0.20, 0.50, 1.00];
params.hollow_box_cost_factors = [0.50, 1.00, 2.00, 3.00];

fprintf('Design parameters loaded:\n');
fprintf('  Load: %.0f lb/inch width\n', params.P_prime);
fprintf('  Tread length: %.0f inches\n', params.L);
fprintf('  Max deflection: %.2f inches\n', params.delta_max);
fprintf('  Bridge span: %.0f feet (%.0f inches)\n', params.bridge_span, params.bridge_span_inches);

end
