================================================
ME501 Footbridge Tread Design - Exported Data
================================================

Export Date: 26-Oct-2025 11:41:59

File List:
-----------

Main data files:
  materials_database.csv       - 8 material properties
  design_parameters.json       - design parameters
  task1_base_case.csv          - task 1 base case (8 rows)
  task3_width_variation.csv    - task 3 width variation (24 rows)
  task2_gfrp_grate.csv         - task 2 GFRP grate (3 rows)
  task2_grate_vs_rect.csv      - task 2 comparison (3 rows)
  task5_hollow_box.csv         - task 5 hollow box (8 rows)
  task4_grooved.csv            - task 4 grooved (3 rows)
  task6_ibeam.csv              - task 6 I-beam (8 rows)
  task7_bridge_cost.csv        - task 7 bridge cost (24 rows)

plot_data/ folder:
  figure1_data.csv             - cost vs width
  figure2_data.csv             - total bridge cost
  figure3_data.csv             - weight comparison
  figure4_data.csv             - thickness comparison
  figure5_data.csv             - performance indices
  figure6_data.csv             - GFRP grate comparison

Data Units:
-----------
  Length: inches (in)
  Weight: pounds (lb)
  Cost: US dollars ($)
  Stress: ksi (1000 psi)
  Modulus: Mpsi (10^6 psi)

Notes:
-----------
1. All data from same FootbridgeAnalysis.m run
2. Task 2 stress concentration factor Kt = 2.5
3. Some task 5/4 configs failed (not physically feasible)
4. CSV files readable by Excel/Python/R
5. JSON file has complete design parameters

