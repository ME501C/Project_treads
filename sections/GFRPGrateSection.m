function result = GFRPGrateSection(material, params, config)
% GFRP grate section with hexagonal hole pattern
% uses stress concentration factor Kt = 2.5 (Peterson's)
% config needs: b, D, X, Y, M, and optional Kt

result = struct();
result.material_name = material.name;
result.section_type = 'GFRP Grate';
result.width = config.b;

b = config.b;
D = config.D;
X = config.X;
Y = config.Y;
M = config.M;

if isfield(config, 'Kt')
    Kt = config.Kt;
else
    Kt = 2.5;  % default from Peterson's
end

P = params.P_prime * b;

% material props
E = material.E * 1e6;
sigma_y = material.sigma_y * 1e3;
rho = material.rho;
material_cost_per_lb = material.cost;
processing_cost_per_lb = 0.20;  % grate processing cost
cost_per_lb = material_cost_per_lb + processing_cost_per_lb;

L = params.L;
delta_max = params.delta_max;

% calc number of horizontal holes N
% width constraint: W = (N-1)*sin(60)*(D+X) + (D+2Y) <= b
sin60 = sqrt(3) / 2;
N_max = floor((b - D - 2*Y) / (sin60 * (D + X))) + 1;
N = max(1, N_max);  % at least 1 hole

% verify width
W_actual = (N - 1) * sin60 * (D + X) + (D + 2*Y);
if W_actual > b
    warning('Width check failed: W=%.3f > b=%.3f, reducing N', W_actual, b);
    N = N - 1;
    W_actual = (N - 1) * sin60 * (D + X) + (D + 2*Y);
end

n_holes = N * M;

% vertical spacing for hexagonal pattern
s = sin60 * (D + X);

% solve for thickness h iteratively
% h is implicit because I_req_strength depends on h through c = h/2

% initial guess - needs to fit all holes
h_init = D + 2*Y;
if M > 1
    h_init = 2*Y + D + (M-1)*s;  % fit M layers
end

h = h_init;
dh = 0.01;  % step size
max_iter = 2000;
converged = false;

% stiffness req for moment of inertia (doesn't depend on h)
I_req_deflect = (P * L^3) / (48 * E * delta_max);

for iter = 1:max_iter
    I_x = computeMomentOfInertia(b, h, D, X, Y, N, M, s);

    % strength req (depends on h)
    c = h / 2;
    M_bending = P * L / 4;
    I_req_strength = Kt * M_bending * c / sigma_y;

    I_req = max(I_req_strength, I_req_deflect);

    if I_x >= I_req
        converged = true;
        break;
    end

    h = h + dh;
end

if ~converged
    warning('GFRP Grate did not converge (b=%.1f), using final h=%.3f', b, h);
end

% which constraint controls
c = h / 2;
M_bending = P * L / 4;
I_req_strength = Kt * M_bending * c / sigma_y;
I_req_deflect = (P * L^3) / (48 * E * delta_max);

if I_req_strength > I_req_deflect
    controlling_constraint = 'Strength (with Kt)';
else
    controlling_constraint = 'Stiffness';
end

% final geometry
I_x = computeMomentOfInertia(b, h, D, X, Y, N, M, s);

% area (rect minus holes)
A_rect = b * h;
A_circle = pi * D^2 / 4;
A_net = A_rect - n_holes * A_circle;

volume = A_net * L;
weight = rho * volume;

% cost calc
material_cost = material_cost_per_lb * weight;
processing_cost = processing_cost_per_lb * weight;

weight_limit = params.weight_limit_per_inch * b;
weight_penalty = 0;
if weight > weight_limit
    weight_penalty = (weight - weight_limit) * params.penalty_rate;
end

total_cost = material_cost + processing_cost + weight_penalty;

% verification with Kt
sigma_actual = Kt * M_bending * c / I_x;
delta_actual = P * L^3 / (48 * E * I_x);

% store results
result.thickness = h;
result.controlling_constraint = controlling_constraint;
result.volume = volume;
result.weight = weight;
result.weight_limit = weight_limit;
result.net_area = A_net;

% grate-specific params
result.grate_params = struct();
result.grate_params.D = D;
result.grate_params.X = X;
result.grate_params.Y = Y;
result.grate_params.N = N;
result.grate_params.M = M;
result.grate_params.Kt = Kt;
result.grate_params.n_holes = n_holes;
result.grate_params.W_actual = W_actual;
result.grate_params.vertical_spacing = s;

result.moment_of_inertia = I_x;

result.material_cost = material_cost;
result.processing_cost = processing_cost;
result.weight_penalty = weight_penalty;
result.total_cost = total_cost;
result.cost_per_lb = cost_per_lb;

result.sigma_actual = sigma_actual / 1e3;  % ksi (includes Kt)
result.delta_actual = delta_actual;
result.strength_ratio = sigma_actual / sigma_y;  % should be <= 1
result.deflection_ratio = delta_actual / delta_max;  % should be <= 1

result.iterations = iter;
result.converged = converged;

end

% helper: compute moment of inertia for grate
function I_x = computeMomentOfInertia(b, h, D, X, Y, N, M, s)
% uses parallel axis theorem: I = I_rect - Σ(I_circle + A_circle * d^2)

I_rect = (1/12) * b * h^3;

% hole center y coords (measured from top)
y_top_ref = zeros(M, 1);
for k = 0:(M-1)
    y_top_ref(k+1) = Y + D/2 + k * s;
end

% net section centroid
A_rect = b * h;
A_circle = pi * D^2 / 4;
n_holes = N * M;

y_rect = h / 2;

% avg y position of all holes (N holes per layer have same y)
y_holes_mean = mean(y_top_ref);

% net centroid from top
y_bar = (A_rect * y_rect - n_holes * A_circle * y_holes_mean) / ...
        (A_rect - n_holes * A_circle);

% subtract holes using parallel axis
I_holes = 0;
I_circle_self = pi * D^4 / 64;

for k = 1:M
    y_layer = y_top_ref(k);
    d_layer = y_layer - y_bar;

    % layer k has N holes
    I_layer = N * (I_circle_self + A_circle * d_layer^2);
    I_holes = I_holes + I_layer;
end

% shift rect to net centroid
d_rect = y_rect - y_bar;
I_rect_shifted = I_rect + A_rect * d_rect^2;

I_x = I_rect_shifted - I_holes;

% make sure it's positive
if I_x < 0
    warning('Calculated negative inertia: I_x = %.3e, setting to small positive', I_x);
    I_x = 1e-6;
end

end
