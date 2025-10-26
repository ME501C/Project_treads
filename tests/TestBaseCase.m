% TestBaseCase.m
% quick test to verify base case results

clear all;
close all;
clc;

fprintf('========================================\n');
fprintf('Testing Base Case\n');
fprintf('========================================\n\n');

% load materials and params
materials = MaterialDatabase();
params = DesignParameters();

fprintf('\nTesting rectangular section, width = 4 inches\n\n');

% test first 3 materials only
fprintf('%-15s %8s %8s %8s %12s\n', 'Material', 'Thick(in)', 'Weight(lb)', 'Vol(in³)', 'Total($)');
fprintf('%s\n', repmat('-', 1, 65));

for i = 1:3
    result = RectangularSection(materials(i), params, 4, 0);

    fprintf('%-15s %8.3f %8.2f %8.2f %12.2f\n', ...
        result.material_name, ...
        result.thickness, ...
        result.weight, ...
        result.volume, ...
        result.total_cost);

    % constraint check
    fprintf('  Constraint check: strength=%.3f, deflection=%.3f, controlling=%s\n', ...
        result.strength_ratio, ...
        result.deflection_ratio, ...
        result.controlling_constraint);
end

fprintf('\nExpected values (from PDF):\n');
fprintf('Steel:           0.500    14.50   200.00        32.25\n');
fprintf('Aluminum:        0.680     6.80   272.00        30.60\n');
fprintf('GFRP:            0.870     5.70   348.00        39.90\n');

fprintf('\nTest complete! Check if results match expected values.\n');
fprintf('\nIf results are correct, run the main program:\n');
fprintf('  >> FootbridgeAnalysis\n');
fprintf('\nThen generate report:\n');
fprintf('  >> GenerateReport\n');
