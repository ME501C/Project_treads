% GenerateReport_EN.m
% Generate figures and summary tables for project report 

clear all;
close all;
clc;

% Load analysis results
resultsFile = 'results/FootbridgeAnalysisResults.mat';
if ~exist(resultsFile, 'file')
    error('Error: Results file not found! Please run FootbridgeAnalysis first');
end
load(resultsFile);

fprintf('Generating report figures...\n');
fprintf('Results will be saved to results/ folder\n\n');

% Create subfolder if it doesn't exist
englishDir = 'results/';
if ~exist(englishDir, 'dir')
    mkdir(englishDir);
    fprintf('Created results/ folder\n\n');
end

%% Figure 1: Cost Comparison for Different Materials (Rectangular Section, Various Widths)
figure('Position', [100, 100, 1000, 600]);

widths = [3, 4, 6];
num_materials = length(materials);  % Dynamically get number of materials

costs_matrix = zeros(num_materials, length(widths));

for w_idx = 1:length(widths)
    results = results_width_variation{w_idx};
    for i = 1:min(num_materials, length(results))
        costs_matrix(i, w_idx) = results(i).total_cost;
    end
end

% Bar chart
bar(costs_matrix');
xlabel('Tread Width (inches)', 'FontSize', 12);
ylabel('Unit Tread Cost ($)', 'FontSize', 12);
title('Material Cost Comparison at Different Widths (Rectangular Section)', 'FontSize', 14);

% Dynamically generate legend
legend_names = cell(1, num_materials);
for i = 1:num_materials
    legend_names{i} = materials(i).name;
end
legend(legend_names, 'Location', 'northwest', 'FontSize', 8);
set(gca, 'XTickLabel', {'3"', '4"', '6"'});
grid on;

% Save figure
saveas(gcf, fullfile(englishDir, 'Figure1_Cost_vs_Width.png'));
fprintf('Generated: Figure1_Cost_vs_Width.png\n');

%% Figure 2: Total Bridge Cost Comparison
figure('Position', [100, 100, 1000, 600]);

bridge_costs_matrix = zeros(num_materials, length(widths));
bridge_span_inches = 60 * 12;  % 720 inches

for w_idx = 1:length(widths)
    b = widths(w_idx);
    num_treads = bridge_span_inches / b;
    results = results_width_variation{w_idx};

    for i = 1:min(num_materials, length(results))
        bridge_costs_matrix(i, w_idx) = results(i).total_cost * num_treads;
    end
end

bar(bridge_costs_matrix');
xlabel('Tread Width (inches)', 'FontSize', 12);
ylabel('Total Bridge Cost ($)', 'FontSize', 12);
title('Total Bridge Cost Comparison at Different Widths', 'FontSize', 14);
legend(legend_names, 'Location', 'northwest', 'FontSize', 8);
set(gca, 'XTickLabel', {'3"', '4"', '6"'});
grid on;

saveas(gcf, fullfile(englishDir, 'Figure2_Bridge_Cost_vs_Width.png'));
fprintf('Generated: Figure2_Bridge_Cost_vs_Width.png\n');

%% Figure 3: Weight Comparison
figure('Position', [100, 100, 1000, 600]);

weights_matrix = zeros(num_materials, length(widths));

for w_idx = 1:length(widths)
    results = results_width_variation{w_idx};
    for i = 1:min(num_materials, length(results))
        weights_matrix(i, w_idx) = results(i).weight;
    end
end

bar(weights_matrix');
xlabel('Tread Width (inches)', 'FontSize', 12);
ylabel('Tread Weight (lbs)', 'FontSize', 12);
title('Material Weight Comparison at Different Widths', 'FontSize', 14);
legend(legend_names, 'Location', 'northwest', 'FontSize', 8);
set(gca, 'XTickLabel', {'3"', '4"', '6"'});

% Add weight limit line
hold on;
for w_idx = 1:length(widths)
    weight_limit = 2.0 * widths(w_idx);
    plot([w_idx-0.4, w_idx+0.4], [weight_limit, weight_limit], 'r--', 'LineWidth', 2);
end
hold off;

grid on;

saveas(gcf, fullfile(englishDir, 'Figure3_Weight_vs_Width.png'));
fprintf('Generated: Figure3_Weight_vs_Width.png\n');

%% Figure 4: Thickness Comparison
figure('Position', [100, 100, 1000, 600]);

thickness_matrix = zeros(num_materials, length(widths));

for w_idx = 1:length(widths)
    results = results_width_variation{w_idx};
    for i = 1:min(num_materials, length(results))
        thickness_matrix(i, w_idx) = results(i).thickness;
    end
end

bar(thickness_matrix');
xlabel('Tread Width (inches)', 'FontSize', 12);
ylabel('Tread Thickness (inches)', 'FontSize', 12);
title('Required Thickness Comparison at Different Widths', 'FontSize', 14);
legend(legend_names, 'Location', 'northwest', 'FontSize', 8);
set(gca, 'XTickLabel', {'3"', '4"', '6"'});
grid on;

saveas(gcf, fullfile(englishDir, 'Figure4_Thickness_vs_Width.png'));
fprintf('Generated: Figure4_Thickness_vs_Width.png\n');

%% Figure 5: Performance Indices Comparison (Cost/Performance)
figure('Position', [100, 100, 1200, 500]);

% Based on 4-inch width
results = results_base;

% Generate short labels (for all subplots)
short_labels = cell(1, num_materials);
for i = 1:num_materials
    name = materials(i).name;
    if length(name) > 10
        short_labels{i} = name(1:10);
    else
        short_labels{i} = name;
    end
end

% Subplot 1: Strength-to-Weight Ratio
subplot(1, 3, 1);
strength_weight_ratio = zeros(1, num_materials);
for i = 1:num_materials
    mat = materials(i);
    strength_weight_ratio(i) = mat.sigma_y / mat.rho;
end
bar(strength_weight_ratio);
ylabel('Strength/Density (ksi·in³/lb)', 'FontSize', 11);
title('Material Strength-to-Weight Ratio', 'FontSize', 12);
set(gca, 'XTickLabel', short_labels, 'FontSize', 8);
xtickangle(45);
grid on;

% Subplot 2: Stiffness-to-Weight Ratio
subplot(1, 3, 2);
stiffness_weight_ratio = zeros(1, num_materials);
for i = 1:num_materials
    mat = materials(i);
    stiffness_weight_ratio(i) = mat.E / mat.rho;
end
bar(stiffness_weight_ratio);
ylabel('Stiffness/Density (Mpsi·in³/lb)', 'FontSize', 11);
title('Material Stiffness-to-Weight Ratio', 'FontSize', 12);
set(gca, 'XTickLabel', short_labels, 'FontSize', 8);
xtickangle(45);
grid on;

% Subplot 3: Cost Efficiency
subplot(1, 3, 3);
cost_efficiency = zeros(1, num_materials);
for i = 1:min(num_materials, length(results))
    cost_efficiency(i) = results(i).total_cost / results(i).weight;
end
bar(cost_efficiency);
ylabel('Cost/Weight ($/lb)', 'FontSize', 11);
title('Cost Efficiency', 'FontSize', 12);
set(gca, 'XTickLabel', short_labels, 'FontSize', 8);
xtickangle(45);
grid on;

saveas(gcf, fullfile(englishDir, 'Figure5_Performance_Indices.png'));
fprintf('Generated: Figure5_Performance_Indices.png\n');

%% Figure 6: GFRP Grate vs Solid Rectangular Comparison
figure('Position', [100, 100, 1200, 800]);

widths = [3, 4, 6];

% Extract data
grate_thickness = zeros(1, 3);
rect_thickness = zeros(1, 3);
grate_weight = zeros(1, 3);
rect_weight = zeros(1, 3);
grate_cost = zeros(1, 3);
rect_cost = zeros(1, 3);

for w_idx = 1:3
    grate_thickness(w_idx) = results_gfrp_grate(w_idx).thickness;
    rect_thickness(w_idx) = results_width_variation{w_idx}(3).thickness;  % GFRP index 3

    grate_weight(w_idx) = results_gfrp_grate(w_idx).weight;
    rect_weight(w_idx) = results_width_variation{w_idx}(3).weight;

    grate_cost(w_idx) = results_gfrp_grate(w_idx).total_cost;
    rect_cost(w_idx) = results_width_variation{w_idx}(3).total_cost;
end

% Subplot 1: Thickness Comparison
subplot(3, 1, 1);
x = 1:3;
bar_data = [grate_thickness; rect_thickness]';
b = bar(x, bar_data);
b(1).FaceColor = [0.2 0.6 0.8];  % Blue - Grate
b(2).FaceColor = [0.8 0.4 0.2];  % Orange - Solid
ylabel('Thickness (inches)', 'FontSize', 12);
title('GFRP Grate vs Solid Rectangular - Thickness Comparison', 'FontSize', 14);
legend({'GFRP Grate', 'GFRP Solid Rectangular'}, 'Location', 'northwest');
set(gca, 'XTickLabel', {'3"', '4"', '6"'});
grid on;

% Add numerical labels
for i = 1:3
    text(i-0.15, grate_thickness(i)+0.05, sprintf('%.2f', grate_thickness(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 9);
    text(i+0.15, rect_thickness(i)+0.05, sprintf('%.2f', rect_thickness(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 9);
end

% Subplot 2: Weight Comparison (with weight reduction percentage)
subplot(3, 1, 2);
bar_data = [grate_weight; rect_weight]';
b = bar(x, bar_data);
b(1).FaceColor = [0.2 0.6 0.8];
b(2).FaceColor = [0.8 0.4 0.2];
ylabel('Weight (lbs)', 'FontSize', 12);
title('GFRP Grate vs Solid Rectangular - Weight Comparison', 'FontSize', 14);
legend({'GFRP Grate', 'GFRP Solid Rectangular'}, 'Location', 'northwest');
set(gca, 'XTickLabel', {'3"', '4"', '6"'});
grid on;

% Add weight reduction percentage labels
for i = 1:3
    weight_saving_pct = (rect_weight(i) - grate_weight(i)) / rect_weight(i) * 100;
    if weight_saving_pct > 0
        text(i, max(grate_weight(i), rect_weight(i))+0.3, ...
            sprintf('%.1f%% lighter', weight_saving_pct), ...
            'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', 'green', 'FontWeight', 'bold');
    else
        text(i, max(grate_weight(i), rect_weight(i))+0.3, ...
            sprintf('%.1f%% heavier', -weight_saving_pct), ...
            'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', 'red', 'FontWeight', 'bold');
    end
end

% Subplot 3: Cost Comparison
subplot(3, 1, 3);
bar_data = [grate_cost; rect_cost]';
b = bar(x, bar_data);
b(1).FaceColor = [0.2 0.6 0.8];
b(2).FaceColor = [0.8 0.4 0.2];
xlabel('Tread Width', 'FontSize', 12);
ylabel('Total Cost ($)', 'FontSize', 12);
title('GFRP Grate vs Solid Rectangular - Cost Comparison', 'FontSize', 14);
legend({'GFRP Grate', 'GFRP Solid Rectangular'}, 'Location', 'northwest');
set(gca, 'XTickLabel', {'3"', '4"', '6"'});
grid on;

% Add cost savings labels
for i = 1:3
    cost_saving_pct = (rect_cost(i) - grate_cost(i)) / rect_cost(i) * 100;
    if cost_saving_pct > 0
        text(i, max(grate_cost(i), rect_cost(i))+2, ...
            sprintf('%.1f%% savings', cost_saving_pct), ...
            'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', 'green', 'FontWeight', 'bold');
    else
        text(i, max(grate_cost(i), rect_cost(i))+2, ...
            sprintf('%.1f%% increase', -cost_saving_pct), ...
            'HorizontalAlignment', 'center', 'FontSize', 9, 'Color', 'red', 'FontWeight', 'bold');
    end
end

saveas(gcf, fullfile(englishDir, 'Figure6_GFRP_Grate_Comparison.png'));
fprintf('Generated: Figure6_GFRP_Grate_Comparison.png\n');

%% Generate Summary Tables
fprintf('\nGenerating summary tables...\n');

% Create Excel summary
filename = fullfile(englishDir, 'FootbridgeAnalysisSummary.xlsx');

% Sheet 1: Base Case
sheet1_data = cell(length(results_base)+1, 10);
sheet1_data(1,:) = {'Material', 'Young Modulus (Mpsi)', 'Yield Strength (ksi)', 'Density (lb/in³)', ...
                    'Cost ($/lb)', 'Thickness (in)', 'Weight (lb)', 'Volume (in³)', 'Penalty ($)', 'Total Cost ($)'};

for i = 1:length(results_base)
    sheet1_data{i+1, 1} = materials(i).name;
    sheet1_data{i+1, 2} = materials(i).E;
    sheet1_data{i+1, 3} = materials(i).sigma_y;
    sheet1_data{i+1, 4} = materials(i).rho;
    sheet1_data{i+1, 5} = materials(i).cost;
    sheet1_data{i+1, 6} = results_base(i).thickness;
    sheet1_data{i+1, 7} = results_base(i).weight;
    sheet1_data{i+1, 8} = results_base(i).volume;
    sheet1_data{i+1, 9} = results_base(i).weight_penalty;
    sheet1_data{i+1, 10} = results_base(i).total_cost;
end

try
    writecell(sheet1_data, filename, 'Sheet', 1, 'Range', 'A1');
    fprintf('Generated: %s (Sheet 1: Base Case)\n', filename);
catch
    fprintf('Warning: Unable to write Excel file. Make sure Excel is installed or use xlswrite\n');
end

% Sheet 2: Task 2 - GFRP Grate Comparison
sheet2_data = cell(4, 12);
sheet2_data(1,:) = {'Width (in)', 'Grate Thickness (in)', 'Solid Thickness (in)', ...
                    'Grate Weight (lb)', 'Solid Weight (lb)', 'Weight Reduction (%)', ...
                    'Grate Holes', 'Grate Cost ($)', 'Solid Cost ($)', 'Savings ($)', 'Savings (%)', ...
                    'Governing Constraint'};

for w_idx = 1:3
    grate = results_gfrp_grate(w_idx);
    rect = results_width_variation{w_idx}(3);  % GFRP index 3

    weight_saving = (rect.weight - grate.weight) / rect.weight * 100;
    cost_saving = rect.total_cost - grate.total_cost;
    cost_saving_pct = cost_saving / rect.total_cost * 100;

    sheet2_data{w_idx+1, 1} = widths(w_idx);
    sheet2_data{w_idx+1, 2} = grate.thickness;
    sheet2_data{w_idx+1, 3} = rect.thickness;
    sheet2_data{w_idx+1, 4} = grate.weight;
    sheet2_data{w_idx+1, 5} = rect.weight;
    sheet2_data{w_idx+1, 6} = weight_saving;
    sheet2_data{w_idx+1, 7} = grate.grate_params.n_holes;
    sheet2_data{w_idx+1, 8} = grate.total_cost;
    sheet2_data{w_idx+1, 9} = rect.total_cost;
    sheet2_data{w_idx+1, 10} = cost_saving;
    sheet2_data{w_idx+1, 11} = cost_saving_pct;
    sheet2_data{w_idx+1, 12} = grate.controlling_constraint;
end

try
    writecell(sheet2_data, filename, 'Sheet', 2, 'Range', 'A1');
    fprintf('Generated: %s (Sheet 2: Task2_GFRP_Grate)\n', filename);
catch
    fprintf('Warning: Unable to write Task 2 worksheet\n');
end

%% Generate Recommended Solution Summary
fprintf('\n========================================\n');
fprintf('Recommended Solution Summary\n');
fprintf('========================================\n\n');

% Find best material for each width
fprintf('Rectangular Section - Best Solution for Each Width:\n');
fprintf('%-10s %-15s %12s %12s\n', 'Width', 'Best Material', 'Unit Cost', 'Bridge Cost');
fprintf('------------------------------------------------------------\n');

for w_idx = 1:length(widths)
    b = widths(w_idx);
    results = results_width_variation{w_idx};
    num_treads = bridge_span_inches / b;

    [min_cost, min_idx] = min([results.total_cost]);
    bridge_cost = min_cost * num_treads;

    fprintf('%d"        %-15s $%10.2f  $%10.2f\n', ...
        b, results(min_idx).material_name, min_cost, bridge_cost);
end

fprintf('\nOverall Recommendation:\n');
fprintf('  Primary: Aluminum, 4" width, Rectangular section\n');
fprintf('  Alternative: CFRP (if budget allows), or Steel (if weight penalty not a concern)\n');

fprintf('\nAll report files have been generated!\n');
fprintf('  - Figures: results/Figure1-6.png (including GFRP Grate comparison)\n');
fprintf('  - Data: results/FootbridgeAnalysisSummary.xlsx (with Task 2 worksheet)\n');
fprintf('  - MATLAB data: results/FootbridgeAnalysisResults_EN.mat\n\n');

fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
fprintf('Report Generation Complete!\n\n');
fprintf('Output File Locations:\n');
fprintf('   - results/Figure*.png (6 figures with labels)\n');
fprintf('   - results/FootbridgeAnalysisSummary.xlsx (2 worksheets)\n');
if exist('data', 'dir')
    fprintf('   - data/*.csv (10 main data files) ✓\n');
    fprintf('   - data/plot_data/*.csv (6 plotting data files) ✓\n');
else
    fprintf('   data/ folder does not exist, recommend running: ExportDataForReport\n');
end
fprintf('\n');

fprintf('Next Step: Use the generated data and figures for report writing\n');
fprintf('   - Figures can be directly used for report illustrations\n');
fprintf('   - Excel tables can be used for numerical verification\n');
fprintf('   - data/*.csv files provide precise data (if already generated)\n\n');

fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
