# ME501 Footbridge Project

Design optimization for footbridge treads. Compares 8 materials across different cross-sections.

## Quick Start

First time setup:
```matlab
>> setup
```

Run the analysis:
```matlab
>> FootbridgeAnalysis
```

Generate figures for report:
```matlab
>> GenerateReport
```

Results go to `results/` folder.

## Quick test

Want to verify it works? Run this first:
```matlab
>> TestBaseCase
```

Should match the PDF values for Steel/Al/GFRP.

## What it does

- 8 materials: Steel, Al, GFRP, Ti, CFRP, etc.
- 5 cross-sections: rectangular, GFRP grate, hollow box, grooved, I-beam
- 3 widths: 3", 4", 6"
- Optimizes for strength, stiffness, weight, cost

Key result: GFRP grate saves weight vs solid rectangular section (Kt=2.5 for stress concentration).
