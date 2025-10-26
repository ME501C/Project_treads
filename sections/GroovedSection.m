function result = GroovedSection(material, params, b, x_config, processing_cost_factor)
% grooved section design with rectangular grooves
% x_config.type can be 'fixed' or 'ratio'
% simplified model with evenly spaced grooves

result = struct();
result.material_name = material.name;
result.section_type = 'Grooved';
result.width = b;

P = params.P_prime * b;

E = material.E * 1e6;
sigma_y = material.sigma_y * 1e3;
rho = material.rho;
cost_per_lb = material.cost * (1 + processing_cost_factor);

L = params.L;
delta_max = params.delta_max;

if strcmp(x_config.type, 'fixed')
    x = x_config.value;  % fixed groove depth
    options = optimset('Display', 'off');
    h = fsolve(@(h) grooved_equations_fixed_x(h, b, x, P, L, sigma_y, delta_max, E), 1.0, options);
else
    % x = h * ratio, solve for h
    options = optimset('Display', 'off');
    h = fsolve(@(h) grooved_equations_ratio_x(h, b, x_config.value, P, L, sigma_y, delta_max, E), 1.0, options);
    x = h * x_config.value;
end

% calc inertia using parallel axis theorem
% assume evenly spaced rectangular grooves
num_grooves = floor(b / 0.5);  % spacing 0.5 in
groove_width = 0.25;

I = calculate_grooved_I(b, h, x, num_grooves, groove_width);

% volume minus grooves
volume_gross = b * L * h;
volume_grooves = num_grooves * groove_width * L * x;
volume = volume_gross - volume_grooves;

weight = rho * volume;
material_cost = cost_per_lb * weight;

weight_limit = params.weight_limit_per_inch * b;
weight_penalty = 0;
if weight > weight_limit
    weight_penalty = (weight - weight_limit) * params.penalty_rate;
end

total_cost = material_cost + weight_penalty;

result.thickness = h;
result.groove_depth = x;
result.num_grooves = num_grooves;
result.groove_width = groove_width;
result.volume = volume;
result.weight = weight;
result.weight_limit = weight_limit;
result.material_cost = material_cost;
result.weight_penalty = weight_penalty;
result.total_cost = total_cost;
result.cost_per_lb = cost_per_lb;
result.processing_cost_factor = processing_cost_factor;
result.moment_of_inertia = I;

c = h / 2;
M = P * L / 4;
sigma_actual = M * c / I;
delta_actual = P * L^3 / (48 * E * I);

result.sigma_actual = sigma_actual / 1e3;
result.delta_actual = delta_actual;
result.strength_ratio = sigma_actual / sigma_y;
result.deflection_ratio = delta_actual / delta_max;

end

% helper: fixed groove depth
function residual = grooved_equations_fixed_x(h, b, x, P, L, sigma_y, delta_max, E)
    if h <= x || h <= 0
        residual = 1e10;
        return;
    end

    num_grooves = floor(b / 0.5);
    groove_width = 0.25;

    I = calculate_grooved_I(b, h, x, num_grooves, groove_width);
    c = h / 2;
    M = P * L / 4;

    sigma = M * c / I;
    eq1 = sigma / sigma_y - 1;

    delta = P * L^3 / (48 * E * I);
    eq2 = delta / delta_max - 1;

    residual = max([eq1, eq2]);
end

% helper: groove depth as ratio of h
function residual = grooved_equations_ratio_x(h, b, ratio, P, L, sigma_y, delta_max, E)
    x = h * ratio;

    if h <= x || h <= 0
        residual = 1e10;
        return;
    end

    num_grooves = floor(b / 0.5);
    groove_width = 0.25;

    I = calculate_grooved_I(b, h, x, num_grooves, groove_width);
    c = h / 2;
    M = P * L / 4;

    sigma = M * c / I;
    eq1 = sigma / sigma_y - 1;

    delta = P * L^3 / (48 * E * I);
    eq2 = delta / delta_max - 1;

    residual = max([eq1, eq2]);
end

% helper: calc grooved section inertia
function I = calculate_grooved_I(b, h, x, num_grooves, groove_width)
    I_gross = (1/12) * b * h^3;

    % subtract grooves using parallel axis
    I_groove_reduction = 0;
    for i = 1:num_grooves
        I_groove_own = (1/12) * groove_width * x^3;
        y_groove = h/2 - x/2;  % distance to neutral axis
        A_groove = groove_width * x;
        I_groove_total = I_groove_own + A_groove * y_groove^2;
        I_groove_reduction = I_groove_reduction + I_groove_total;
    end

    % conservative estimate
    I = I_gross - I_groove_reduction;

    if I <= 0
        I = I_gross * 0.5;  % keep at least 50%
    end
end
