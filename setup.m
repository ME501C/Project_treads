% setup.m
% path setup for ME501 footbridge project
% adds all subfolders to MATLAB path
%
% usage:
%   >> cd /mnt/f/Nors_docs/Matlab/UW/Courses/ME501C/project
%   >> setup
%   >> FootbridgeAnalysis
%
% note: saves path permanently using savepath

function setup()
    fprintf('\n');
    fprintf('==================================================\n');
    fprintf('ME501 Footbridge Tread Design - Path Setup\n');
    fprintf('==================================================\n\n');

    % get project root directory
    projectRoot = fileparts(mfilename('fullpath'));

    % subfolders to add
    folders = {
        'core'      % data and params
        'sections'  % cross-section modules
        'utils'     % utilities
        'main'      % main scripts
        'tests'     % test scripts
        'results'   % output folder
    };

    fprintf('Adding folders to MATLAB path:\n');
    fprintf('--------------------------------------------------\n');

    % add all folders to path
    success_count = 0;
    for i = 1:length(folders)
        folderPath = fullfile(projectRoot, folders{i});
        if exist(folderPath, 'dir')
            addpath(folderPath);
            fprintf('  ✓ %s/\n', folders{i});
            success_count = success_count + 1;
        else
            fprintf('  ✗ %s/ (folder not found)\n', folders{i});
        end
    end

    fprintf('--------------------------------------------------\n');
    fprintf('Successfully added %d/%d folders\n\n', success_count, length(folders));

    % make sure results folder exists
    resultsPath = fullfile(projectRoot, 'results');
    if ~exist(resultsPath, 'dir')
        mkdir(resultsPath);
        fprintf('✓ Created results/ folder\n\n');
    end

    % save path permanently
    fprintf('Saving path settings...\n');
    try
        savepath;
        fprintf('✓ Path saved permanently!\n');
        fprintf('  (MATLAB will auto-load these paths next time)\n\n');
    catch ME
        fprintf('⚠ Warning: could not save path permanently\n');
        fprintf('  Reason: %s\n', ME.message);
        fprintf('  Solution: run setup before each session\n\n');
    end

    % usage instructions
    fprintf('==================================================\n');
    fprintf('Setup complete! Now you can run:\n');
    fprintf('==================================================\n');
    fprintf('\n');
    fprintf('1. Quick test (verify correctness):\n');
    fprintf('   >> TestBaseCase\n\n');
    fprintf('2. Full analysis (all tasks, 5-10 min):\n');
    fprintf('   >> FootbridgeAnalysis\n\n');
    fprintf('3. Generate report figures:\n');
    fprintf('   >> GenerateReport\n\n');
    fprintf('4. View project structure:\n');
    fprintf('   >> type START_HERE.md\n\n');
    fprintf('==================================================\n');
    fprintf('Tip: all results saved in results/ folder\n');
    fprintf('==================================================\n\n');
end
