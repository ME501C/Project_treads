function result = HollowBoxSection(material, params, b, config, processing_cost_factor)
% hollow box section design
% config.type can be 'square', 'fixed_t', or 'fixed_h'

result = struct();
result.material_name = material.name;
result.section_type = 'Hollow Box';
result.width = b;
result.config_type = config.type;

P = params.P_prime * b;

E = material.E * 1e6;
sigma_y = material.sigma_y * 1e3;
rho = material.rho;
cost_per_lb = material.cost * (1 + processing_cost_factor);

L = params.L;
delta_max = params.delta_max;

bo = b;  % outer width = tread width

switch config.type
    case 'square'
        % square box: ho = bo, solve for t
        options = optimset('Display', 'off');
        t = fsolve(@(t) box_equations(t, bo, bo, P, L, sigma_y, delta_max, E), 0.1, options);

        ho = bo;
        hi = ho - 2*t;
        bi = bo - 2*t;

    case 'fixed_t'
        % fixed wall thickness, solve for ho
        t = config.t;

        options = optimset('Display', 'off');
        ho = fsolve(@(ho) box_equations_fixed_t(ho, bo, t, P, L, sigma_y, delta_max, E), 2*t+0.5, options);

        hi = ho - 2*t;
        bi = bo - 2*t;

    case 'fixed_h'
        % fixed height, solve for t
        ho = config.ho;

        options = optimset('Display', 'off');
        t = fsolve(@(t) box_equations(t, bo, ho, P, L, sigma_y, delta_max, E), 0.1, options);

        hi = ho - 2*t;
        bi = bo - 2*t;

    otherwise
        error('Unknown configuration type');
end

I = (1/12) * (bo * ho^3 - bi * hi^3);

% hollow box volume
volume = bo * ho * L - bi * hi * L;
weight = rho * volume;
material_cost = cost_per_lb * weight;

weight_limit = params.weight_limit_per_inch * b;
weight_penalty = 0;
if weight > weight_limit
    weight_penalty = (weight - weight_limit) * params.penalty_rate;
end

total_cost = material_cost + weight_penalty;

result.outer_width = bo;
result.outer_height = ho;
result.inner_width = bi;
result.inner_height = hi;
result.thickness = t;
result.volume = volume;
result.weight = weight;
result.weight_limit = weight_limit;
result.material_cost = material_cost;
result.weight_penalty = weight_penalty;
result.total_cost = total_cost;
result.cost_per_lb = cost_per_lb;
result.processing_cost_factor = processing_cost_factor;
result.moment_of_inertia = I;

% verify design
c = ho / 2;
M = P * L / 4;
sigma_actual = M * c / I;
delta_actual = P * L^3 / (48 * E * I);

result.sigma_actual = sigma_actual / 1e3;
result.delta_actual = delta_actual;
result.strength_ratio = sigma_actual / sigma_y;
result.deflection_ratio = delta_actual / delta_max;

end

% helper: residual for square or fixed height
function residual = box_equations(t, bo, ho, P, L, sigma_y, delta_max, E)
    bi = bo - 2*t;
    hi = ho - 2*t;

    if bi <= 0 || hi <= 0
        residual = 1e10;
        return;
    end

    I = (1/12) * (bo * ho^3 - bi * hi^3);
    c = ho / 2;
    M = P * L / 4;

    sigma = M * c / I;
    eq1 = sigma / sigma_y - 1;  % should be <= 0

    delta = P * L^3 / (48 * E * I);
    eq2 = delta / delta_max - 1;  % should be <= 0

    residual = max([eq1, eq2]);
end

% helper: residual for fixed wall thickness
function residual = box_equations_fixed_t(ho, bo, t, P, L, sigma_y, delta_max, E)
    bi = bo - 2*t;
    hi = ho - 2*t;

    if hi <= 0
        residual = 1e10;
        return;
    end

    I = (1/12) * (bo * ho^3 - bi * hi^3);
    c = ho / 2;
    M = P * L / 4;

    sigma = M * c / I;
    eq1 = sigma / sigma_y - 1;

    delta = P * L^3 / (48 * E * I);
    eq2 = delta / delta_max - 1;

    residual = max([eq1, eq2]);
end
