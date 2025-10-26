function materials = MaterialDatabase()
% material database for bridge design
% returns struct with E, sigma_y, rho, cost etc.

materials = struct('name', {}, 'E', {}, 'sigma_y', {}, 'rho', {}, 'cost', {}, 'source', {});

% original materials from spec
materials(1).name = 'Steel (Stainless)';
materials(1).E = 28;
materials(1).sigma_y = 75;
materials(1).rho = 0.29;
materials(1).cost = 2.00;
materials(1).source = 'Project specification';

materials(2).name = 'Aluminum';
materials(2).E = 10;
materials(2).sigma_y = 40;
materials(2).rho = 0.10;
materials(2).cost = 4.50;
materials(2).source = 'Project specification';

materials(3).name = 'GFRP';
materials(3).E = 4;
materials(3).sigma_y = 45;
materials(3).rho = 0.065;
materials(3).cost = 7.00;
materials(3).source = 'Project specification';

% Al 7075-T6 - high strength aluminum, from Matweb
materials(4).name = 'Al 7075-T6';
materials(4).E = 10.4;
materials(4).sigma_y = 73;
materials(4).rho = 0.102;
materials(4).cost = 7.50;         % estimated
materials(4).source = 'Matweb (https://www.matweb.com/search/DataSheet.aspx?MatGUID=4f19a42be69454608909bf437f9c51b7d)';

% Al 6061-T6 - general purpose aluminum
materials(5).name = 'Al 6061-T6';
materials(5).E = 10.0;
materials(5).sigma_y = 40;
materials(5).rho = 0.0975;
materials(5).cost = 3.25;
materials(5).source = 'Matweb (https://www.matweb.com/search/DataSheet.aspx?MatGUID=b8d453e16e09b054b07d96e4126e0948f1fd20a8&ckck=1)';

% AISI 1018 steel - cold drawn
materials(6).name = 'AISI 1018 Cold Drawn';
materials(6).E = 29.0;
materials(6).sigma_y = 53.7;
materials(6).rho = 0.284;
materials(6).cost = 0.40;         % cheap!
materials(6).source = 'Matweb (https://www.matweb.com/search/DataSheet.aspx?MatGUID=3a9cc570fbb24119f09cc570fbb24119f09db2a53e2421)';

% CFRP - carbon fiber composite
materials(7).name = 'CFRP';
materials(7).E = 10.152;
materials(7).sigma_y = 13.954;
materials(7).rho = 0.0578;
materials(7).cost = 11.50;
materials(7).source = 'Performance Composites Ltd. (https://www.performance-composites.com/carbonfibre/mechanicalproperties_2.asp)';

% Ti-6Al-4V titanium alloy
materials(8).name = 'Ti-6Al-4V';
materials(8).E = 16.51;
materials(8).sigma_y = 128;
materials(8).rho = 0.16;
materials(8).cost = 20.00;        % expensive
materials(8).source = 'Matweb (https://www.matweb.com/search/DataSheet.aspx?MatGUID=a0655d261898456b958e5f825285190)';

fprintf('Material database loaded, %d materials total\n', length(materials));
fprintf('\nOriginal materials (project specification):\n');
fprintf('  1. %s\n', materials(1).name);
fprintf('  2. %s\n', materials(2).name);
fprintf('  3. %s\n', materials(3).name);
fprintf('\nAdditional materials (from Matweb and other sources):\n');
for i = 4:length(materials)
    fprintf('  %d. %s\n', i, materials(i).name);
    fprintf('     E=%.1f Mpsi, σy=%.1f ksi, ρ=%.4f lb/in³, cost=$%.2f/lb\n', ...
        materials(i).E, materials(i).sigma_y, materials(i).rho, materials(i).cost);
end

end
