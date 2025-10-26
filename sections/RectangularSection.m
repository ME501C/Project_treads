function result = RectangularSection(material, params, b, processing_cost_factor)
% rectangular section design calcs
% returns struct with thickness, weight, cost, etc.

if nargin < 4
    processing_cost_factor = 0;
end

result = struct();
result.material_name = material.name;
result.section_type = 'Rectangular';
result.width = b;

P = params.P_prime * b;  % total load

% material props (convert units)
E = material.E * 1e6;              % psi
sigma_y = material.sigma_y * 1e3;  % psi
rho = material.rho;                % lb/in^3
cost_per_lb = material.cost * (1 + processing_cost_factor);

L = params.L;
delta_max = params.delta_max;

% strength constraint
h_strength = sqrt(3 * P * L / (2 * b * sigma_y));

% stiffness constraint
h_stiffness = (P * L^3 / (4 * b * delta_max * E))^(1/3);

% take the larger one
h = max(h_strength, h_stiffness);

if h_strength > h_stiffness
    controlling_constraint = 'Strength';
else
    controlling_constraint = 'Stiffness';
end

volume = b * L * h;
weight = rho * volume;
material_cost = cost_per_lb * weight;

% weight penalty
weight_limit = params.weight_limit_per_inch * b;
weight_penalty = 0;
if weight > weight_limit
    weight_penalty = (weight - weight_limit) * params.penalty_rate;
end

total_cost = material_cost + weight_penalty;

% store results
result.h_strength = h_strength;
result.h_stiffness = h_stiffness;
result.thickness = h;
result.controlling_constraint = controlling_constraint;
result.volume = volume;
result.weight = weight;
result.weight_limit = weight_limit;
result.material_cost = material_cost;
result.weight_penalty = weight_penalty;
result.total_cost = total_cost;
result.cost_per_lb = cost_per_lb;
result.processing_cost_factor = processing_cost_factor;

% moment of inertia for verification
I = (1/12) * b * h^3;
result.moment_of_inertia = I;

% verify design
c = h / 2;
M = P * L / 4;
sigma_actual = M * c / I;
delta_actual = P * L^3 / (48 * E * I);

result.sigma_actual = sigma_actual / 1e3;  % ksi
result.delta_actual = delta_actual;
result.strength_ratio = sigma_actual / sigma_y;  % should be <= 1
result.deflection_ratio = delta_actual / delta_max;  % should be <= 1

end
