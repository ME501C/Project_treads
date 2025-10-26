function result = IBeamSection(material, params, b, config, processing_cost_factor)
% I-beam section design (custom section)
% assumes tf = h/6 (typical ratio)

result = struct();
result.material_name = material.name;
result.section_type = 'I-Beam';
result.width = b;

P = params.P_prime * b;

E = material.E * 1e6;
sigma_y = material.sigma_y * 1e3;
rho = material.rho;
cost_per_lb = material.cost * (1 + processing_cost_factor);

L = params.L;
delta_max = params.delta_max;

% I-beam geometry
bf = b;  % flange width = tread width
tw = b / 4;  % web width (assume 1/4 of width)

if isfield(config, 'web_width')
    tw = config.web_width;
end

% solve for total height h and flange thickness tf
% assume tf = h/6 (typical proportion)
options = optimset('Display', 'off');
h = fsolve(@(h) ibeam_equations(h, bf, tw, P, L, sigma_y, delta_max, E), 1.0, options);

tf = h / 6;
hw = h - 2 * tf;  % web height

% calc I-beam inertia: I = I_flanges + I_web
I_top_flange = (1/12) * bf * tf^3 + bf * tf * ((h - tf)/2)^2;
I_bottom_flange = (1/12) * bf * tf^3 + bf * tf * ((h - tf)/2)^2;
I_web = (1/12) * tw * hw^3;

I = I_top_flange + I_bottom_flange + I_web;

% volume
volume_flanges = 2 * bf * tf * L;
volume_web = tw * hw * L;
volume = volume_flanges + volume_web;

weight = rho * volume;
material_cost = cost_per_lb * weight;

weight_limit = params.weight_limit_per_inch * b;
weight_penalty = 0;
if weight > weight_limit
    weight_penalty = (weight - weight_limit) * params.penalty_rate;
end

total_cost = material_cost + weight_penalty;

result.total_height = h;
result.flange_width = bf;
result.flange_thickness = tf;
result.web_width = tw;
result.web_height = hw;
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

% helper: I-beam equations
function residual = ibeam_equations(h, bf, tw, P, L, sigma_y, delta_max, E)
    if h <= 0
        residual = 1e10;
        return;
    end

    tf = h / 6;
    hw = h - 2 * tf;

    if hw <= 0
        residual = 1e10;
        return;
    end

    I_top_flange = (1/12) * bf * tf^3 + bf * tf * ((h - tf)/2)^2;
    I_bottom_flange = (1/12) * bf * tf^3 + bf * tf * ((h - tf)/2)^2;
    I_web = (1/12) * tw * hw^3;
    I = I_top_flange + I_bottom_flange + I_web;

    c = h / 2;
    M = P * L / 4;

    sigma = M * c / I;
    eq1 = sigma / sigma_y - 1;

    delta = P * L^3 / (48 * E * I);
    eq2 = delta / delta_max - 1;

    residual = max([eq1, eq2]);
end
