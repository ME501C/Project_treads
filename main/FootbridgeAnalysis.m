% FootbridgeAnalysis_EN.m
% ME501 Footbridge Tread Design Project - Main Program 
%
% This program analyzes tread designs using different materials and cross-sectional shapes
% and calculates costs for the entire bridge span

clear all;
close all;
clc;

fprintf('==================================================\n');
fprintf('ME501 Footbridge Tread Design Analysis\n');
fprintf('==================================================\n\n');

%% 1. Load materials and design parameters
materials = MaterialDatabase();
params = DesignParameters();

%% 2. Task 1: Base Case - Rectangular Section, 4-inch Width
fprintf('\n========== Task 1: Base Case Analysis ==========\n');
fprintf('Rectangular section, width = 4 inches\n\n');

b_base = 4;  % inches

for i = 1:length(materials)
    results_base(i) = RectangularSection(materials(i), params, b_base, 0);
end

% Display base case results
DisplayResults(results_base, 'Base Case Rectangular (b=4")');

% Verify against documented examples
fprintf('\nVerify Base Case (Compare with PDF examples):\n');
fprintf('Material      Thickness(in)  Weight(lbs)  Total Cost($/tread)\n');
fprintf('------------------------------------------------------------\n');
for i = 1:3
    fprintf('%-12s  %6.2f         %6.1f        $%6.2f\n', ...
        results_base(i).material_name, ...
        results_base(i).thickness, ...
        results_base(i).weight, ...
        results_base(i).total_cost);
end
fprintf('\nExpected values (PDF):\n');
fprintf('Steel:        0.50           14.5         $32.25\n');
fprintf('Aluminum:     0.68            6.8         $30.60\n');
fprintf('GFRP:         0.87            5.7         $55.30\n');

%% 3. Task 3: Width Variation Analysis
fprintf('\n\n========== Task 3: Width Variation Analysis ==========\n');

widths = [3, 4, 6];
results_width_variation = cell(length(widths), 1);

for w_idx = 1:length(widths)
    b = widths(w_idx);
    fprintf('\n----- Width = %d inches -----\n', b);

    for i = 1:length(materials)
        results_temp(i) = RectangularSection(materials(i), params, b, 0);
    end

    results_width_variation{w_idx} = results_temp;
    DisplayResults(results_temp, sprintf('Rectangular Section (b=%d")', b));
end

%% 4. Task 2: GFRP Grate/Mat Section Analysis
fprintf('\n\n========== Task 2: GFRP Grate/Mat Section Analysis ==========\n');
fprintf('Based on revised approach from task2.md\n');
fprintf('Using hexagonal hole pattern, stress concentration factor Kt = 2.5\n\n');

% Extract GFRP material (index 3)
gfrp_material = materials(3);

% Define grate configurations optimized for different widths
grate_configs = struct();

% Configuration 1: b = 3"
grate_configs(1).b = 3;
grate_configs(1).D = 0.75;   % Hole diameter (inches)
grate_configs(1).X = 0.25;   % Rib width (inches)
grate_configs(1).Y = 0.20;   % Edge clearance (inches)
grate_configs(1).M = 1;      % Number of vertical layers

% Configuration 2: b = 4"
grate_configs(2).b = 4;
grate_configs(2).D = 0.875;
grate_configs(2).X = 0.30;
grate_configs(2).Y = 0.25;
grate_configs(2).M = 1;

% Configuration 3: b = 6"
grate_configs(3).b = 6;
grate_configs(3).D = 1.00;
grate_configs(3).X = 0.35;
grate_configs(3).Y = 0.25;
grate_configs(3).M = 2;      % Use 2 layers for wider boards

% Perform GFRP grate analysis for each width
for w_idx = 1:3
    config = grate_configs(w_idx);

    fprintf('\n----- Width = %d inches -----\n', config.b);
    fprintf('Configuration: D=%.3f", X=%.3f", Y=%.3f", M=%d\n', ...
        config.D, config.X, config.Y, config.M);

    % Calculate GFRP grate
    results_grate(w_idx) = GFRPGrateSection(gfrp_material, params, config);

    % Get corresponding solid rectangular GFRP (from Task 3 results)
    results_rect_gfrp = results_width_variation{w_idx}(3);  % Index 3 is GFRP

    % Display comparison
    fprintf('\nComparison: GFRP Grate vs Solid Rectangular GFRP:\n');
    fprintf('------------------------------------------------------------------------\n');
    fprintf('Type              Thickness(in)  Weight(lb)  Holes  Total Cost($)  vs Solid\n');
    fprintf('------------------------------------------------------------------------\n');

    % Grate
    fprintf('GFRP Grate        %8.3f       %8.2f  %6d  %10.2f  ', ...
        results_grate(w_idx).thickness, ...
        results_grate(w_idx).weight, ...
        results_grate(w_idx).grate_params.n_holes, ...
        results_grate(w_idx).total_cost);

    % Calculate cost savings percentage
    cost_saving_pct = (results_rect_gfrp.total_cost - results_grate(w_idx).total_cost) / ...
                      results_rect_gfrp.total_cost * 100;
    fprintf('%+.1f%%\n', cost_saving_pct);

    % Solid rectangular
    fprintf('GFRP Solid Rect   %8.3f       %8.2f  %6d  %10.2f  Baseline\n', ...
        results_rect_gfrp.thickness, ...
        results_rect_gfrp.weight, ...
        0, ...
        results_rect_gfrp.total_cost);

    % Detailed comparison
    weight_diff = results_grate(w_idx).weight - results_rect_gfrp.weight;
    weight_diff_pct = weight_diff / results_rect_gfrp.weight * 100;
    cost_diff = results_grate(w_idx).total_cost - results_rect_gfrp.total_cost;

    fprintf('------------------------------------------------------------------------\n');
    fprintf('Savings: Weight %+.2f lb (%+.1f%%), Cost $%+.2f (%+.1f%%)\n', ...
        weight_diff, weight_diff_pct, cost_diff, cost_saving_pct);

    % Display constraint information
    fprintf('Governing Constraint: %s (Strength Ratio=%.3f, Deflection Ratio=%.3f)\n', ...
        results_grate(w_idx).controlling_constraint, ...
        results_grate(w_idx).strength_ratio, ...
        results_grate(w_idx).deflection_ratio);
end

% Save GFRP grate results
results_gfrp_grate = results_grate;

%% 5. Calculate Total Bridge Cost (Task 7)
fprintf('\n\n========== Task 7: Total Bridge Cost Calculation ==========\n');
fprintf('Bridge span: %.0f feet = %.0f inches\n\n', params.bridge_span, params.bridge_span_inches);

for w_idx = 1:length(widths)
    b = widths(w_idx);
    num_treads = params.bridge_span_inches / b;

    fprintf('Width = %d inches, Number of treads required = %.0f\n', b, num_treads);
    fprintf('Material      Unit Cost   Total Bridge Cost\n');
    fprintf('----------------------------------------------------\n');

    results_temp = results_width_variation{w_idx};
    for i = 1:length(materials)
        bridge_cost = results_temp(i).total_cost * num_treads;
        fprintf('%-12s  $%7.2f    $%9.2f\n', ...
            results_temp(i).material_name, ...
            results_temp(i).total_cost, ...
            bridge_cost);
    end
    fprintf('\n');
end

%% 6. Task 5: Hollow Box Section Analysis
fprintf('\n\n========== Task 5: Hollow Box Section Analysis ==========\n');

% 5.i) Square box
fprintf('\n----- 5(i): Square Box (ho = bo) -----\n');
config_square.type = 'square';

for i = 1:length(materials)
    try
        results_box_square(i) = HollowBoxSection(materials(i), params, b_base, config_square, 0);
    catch
        fprintf('Warning: Square box solution failed for %s\n', materials(i).name);
        results_box_square(i).material_name = materials(i).name;
        results_box_square(i).total_cost = inf;
    end
end

DisplayResults(results_box_square, 'Square Hollow Box (b=4")');

% 5.ii) Fixed wall thickness t = 0.050"
fprintf('\n----- 5(ii): Fixed Wall Thickness t = 0.050" -----\n');
config_fixed_t.type = 'fixed_t';
config_fixed_t.t = 0.050;

processing_factors = [0.50, 1.00, 2.00, 3.00];
for pf_idx = 1:length(processing_factors)
    pf = processing_factors(pf_idx);
    fprintf('\nProcessing cost increase: %.0f%%\n', pf * 100);

    for i = 1:length(materials)
        try
            results_temp(i) = HollowBoxSection(materials(i), params, b_base, config_fixed_t, pf);
        catch
            fprintf('Warning: Solution failed for %s\n', materials(i).name);
            results_temp(i).material_name = materials(i).name;
            results_temp(i).total_cost = inf;
        end
    end

    DisplayResults(results_temp, sprintf('Hollow Box t=0.050" (+%.0f%%)', pf*100));
end

% 5.iii) Fixed wall thickness t = 0.100"
fprintf('\n----- 5(iii): Fixed Wall Thickness t = 0.100" -----\n');
config_fixed_t.t = 0.100;

for pf_idx = 1:length(processing_factors)
    pf = processing_factors(pf_idx);
    fprintf('\nProcessing cost increase: %.0f%%\n', pf * 100);

    for i = 1:length(materials)
        try
            results_temp(i) = HollowBoxSection(materials(i), params, b_base, config_fixed_t, pf);
        catch
            fprintf('Warning: Solution failed for %s\n', materials(i).name);
            results_temp(i).material_name = materials(i).name;
            results_temp(i).total_cost = inf;
        end
    end

    DisplayResults(results_temp, sprintf('Hollow Box t=0.100" (+%.0f%%)', pf*100));
end

% 5.iv) Fixed height ho = 2"
fprintf('\n----- 5(iv): Fixed Height ho = 2" -----\n');
config_fixed_h.type = 'fixed_h';
config_fixed_h.ho = 2.0;

for w_idx = 1:length(widths)
    b = widths(w_idx);
    fprintf('\nWidth = %d inches\n', b);

    for pf_idx = 1:2  % Only display first two processing costs
        pf = processing_factors(pf_idx);
        fprintf('  Processing cost increase: %.0f%%\n', pf * 100);

        for i = 1:length(materials)
            try
                results_temp(i) = HollowBoxSection(materials(i), params, b, config_fixed_h, pf);
            catch
                fprintf('  Warning: Solution failed for %s\n', materials(i).name);
                results_temp(i).material_name = materials(i).name;
                results_temp(i).total_cost = inf;
            end
        end

        DisplayResults(results_temp, sprintf('Hollow Box ho=2" b=%d" (+%.0f%%)', b, pf*100));
    end
end

%% 7. Task 4: Grooved Section Analysis
fprintf('\n\n========== Task 4: Grooved Section Analysis ==========\n');

% 4.i) x = 0.25" (assumed value)
fprintf('\n----- 4(i): Fixed Groove Depth x = 0.25" -----\n');
x_config_fixed.type = 'fixed';
x_config_fixed.value = 0.25;

for i = 1:3  % Only analyze first 3 materials
    try
        results_grooved_fixed(i) = GroovedSection(materials(i), params, b_base, x_config_fixed, 0);
    catch
        fprintf('Warning: Grooved section solution failed for %s\n', materials(i).name);
        results_grooved_fixed(i).material_name = materials(i).name;
        results_grooved_fixed(i).total_cost = inf;
    end
end

DisplayResults(results_grooved_fixed, 'Grooved Section x=0.25"');

% 4.ii) x = h/3
fprintf('\n----- 4(ii): Groove Depth x = h/3 -----\n');
x_config_ratio.type = 'ratio';
x_config_ratio.value = 1/3;

processing_factors_grooved = [0, 0.20, 0.50, 1.00];
for pf_idx = 1:2  % Only display first two
    pf = processing_factors_grooved(pf_idx);
    fprintf('\nProcessing cost increase: %.0f%%\n', pf * 100);

    for i = 1:3
        try
            results_temp(i) = GroovedSection(materials(i), params, b_base, x_config_ratio, pf);
        catch
            fprintf('Warning: Solution failed for %s\n', materials(i).name);
            results_temp(i).material_name = materials(i).name;
            results_temp(i).total_cost = inf;
        end
    end

    DisplayResults(results_temp, sprintf('Grooved Section x=h/3 (+%.0f%%)', pf*100));
end

%% 8. Task 6: I-Beam Section (Custom Cross-Section)
fprintf('\n\n========== Task 6: I-Beam Section (Custom Design) ==========\n');

config_ibeam = struct();

for i = 1:length(materials)
    try
        results_ibeam(i) = IBeamSection(materials(i), params, b_base, config_ibeam, 0.50);
    catch
        fprintf('Warning: I-beam solution failed for %s\n', materials(i).name);
        results_ibeam(i).material_name = materials(i).name;
        results_ibeam(i).total_cost = inf;
    end
end

DisplayResults(results_ibeam, 'I-Beam Section (b=4", +50%)');

%% 9. Save Results
fprintf('\n\n========== Saving Results ==========\n');

% Ensure results folder exists
resultsDir = 'results';
if ~exist(resultsDir, 'dir')
    mkdir(resultsDir);
    fprintf('Created results/ folder\n');
end

% Save results to results folder
save(fullfile(resultsDir, 'FootbridgeAnalysisResults.mat'), ...
     'results_base', 'results_width_variation', 'results_gfrp_grate', ...
     'results_box_square', 'results_grooved_fixed', 'results_ibeam', ...
     'materials', 'params');
fprintf('All results saved to results/FootbridgeAnalysisResults_EN.mat\n');

fprintf('\n\n========== Analysis Complete ==========\n');
fprintf('All results have been saved to results/FootbridgeAnalysisResults.mat\n\n');

fprintf('Next Steps (please execute in order):\n');
fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n');

fprintf('Step 1: Export data to data/ folder (for report writing)\n');
fprintf('   Command: ExportDataForReport\n');
fprintf('   Output: 17 CSV/JSON files → data/ folder\n');
fprintf('   Duration: ~10-30 seconds\n\n');

fprintf('Step 2: Generate figures and Excel summary\n');
fprintf('   Command: GenerateReport_EN\n');
fprintf('   Output: 6 figures + Excel table → results/ folder\n');
fprintf('   Duration: ~2-3 minutes\n\n');

fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
fprintf('Tip: After completing the above steps, all data and figures\n');
fprintf('        will be ready for use in the project report.\n\n');

fprintf('Note: If you modify analysis parameters, you need to rerun this program,\n');
fprintf('        then execute Steps 1 and 2 sequentially.\n\n');
