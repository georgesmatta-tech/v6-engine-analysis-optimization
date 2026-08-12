# V6 Engine — CAD, Motion Analysis and Kinematic Optimization

This project combines two university studies built around the same V6 engine model:

- **Computer-Aided Design:** SolidWorks modelling, assembly, motion analysis, and connecting-rod stress analysis.
- **Kinematics of Machines:** analytical slider-crank modelling and MATLAB-based connecting-rod length optimization.

The aim was to move from a physical CAD model to an analytical mechanism model, then study how connecting-rod geometry affects piston motion smoothness and side thrust.

## Project overview

![V6 engine model](docs/figures/v6_engine_model.png)

The V6 engine was modelled and assembled in SolidWorks from reference dimensions. A simplified moving assembly containing the engine block, crankshaft, connecting rods, and pistons was then used for motion analysis.

The motion-study results were used as physical constraints for the MATLAB analysis:

- operating speed: **1500 RPM**
- piston stroke: **80 mm**
- crank radius: **40 mm**
- baseline connecting-rod length: **146 mm**
- peak SolidWorks motor torque: **262.213 N·m**

## SolidWorks motion analysis

The crankshaft was driven at a constant **1500 RPM** and the simulation was run for 5 seconds.

The study evaluated:

- motor torque required to maintain constant speed
- piston linear velocity
- piston displacement

The model produced:

- average required torque: **208.516 N·m**
- peak required torque: **262.213 N·m**
- maximum piston velocity: **7575 mm/s**
- piston displacement range: **106–186 mm**
- resulting stroke: **80 mm**

### Motor torque

![SolidWorks motor torque](docs/figures/solidworks_motor_torque.png)

### Piston displacement

![SolidWorks piston displacement](docs/figures/solidworks_piston_displacement.png)

## Analytical slider-crank model

The piston mechanism was represented as an inline slider-crank with:

- `a` = crank radius
- `b` = connecting-rod length
- `θ` = crank angle
- `y` = piston position

The MATLAB model evaluates piston position using the loop-closure relation and numerically differentiates it to obtain:

- velocity
- acceleration
- jerk

Connecting-rod length was then varied from **100 mm to 200 mm** while keeping the 40 mm crank radius and 1500 RPM operating speed fixed.

## MATLAB design study

The MATLAB source is available here:

[`matlab/v6_kinematics_optimization.m`](matlab/v6_kinematics_optimization.m)

Within the selected design range, peak jerk decreases as the connecting rod becomes longer. The study selected **200 mm** as the practical design point at the upper end of the investigated range.

This should be interpreted as a **constrained design choice**, not an unconstrained mathematical optimum: extending the rod indefinitely continues to reduce the calculated peak jerk, but eventually becomes impractical because of engine packaging and geometry.

![Rod length optimization](docs/figures/rod_length_optimization.png)

## Baseline vs redesigned linkage

The original **146 mm** rod and the selected **200 mm** rod were compared using three metrics:

| Metric | 146 mm baseline | 200 mm design | Change |
|---|---:|---:|---:|
| Peak jerk | 212.10 × 10³ mm/s³ | 189.97 × 10³ mm/s³ | **−10.4%** |
| RMS jerk | 338.77 × 10³ mm/s³ | 319.13 × 10³ mm/s³ | **−5.8%** |
| Peak side thrust | 2.47 kN | 1.63 kN | **−34%** |

![Performance comparison](docs/figures/performance_comparison.png)

The results show that increasing the rod length reduced both jerk and the predicted lateral force exerted by the piston on the cylinder wall.

## Connecting-rod stress analysis

A separate SolidWorks static study was performed on the connecting rod using the peak motion-study torque as the basis for the applied load.

Using a crank radius of 40 mm:

- calculated compressive piston/rod load: **6555.3 N**
- connecting-rod material: **AISI 4340 steel**
- maximum von Mises stress: **36.592 MPa**
- minimum reported factor of safety: **19.4**

![Connecting rod von Mises stress](docs/figures/connecting_rod_von_mises_stress.png)

The high factor of safety suggests that the analysed design is conservative under the selected loading assumptions and could be investigated further for material or mass optimization.

## Repository structure

```text
V6_Engine_Analysis_GitHub/
├── README.md
├── .gitignore
├── matlab/
│   └── v6_kinematics_optimization.m
└── docs/
    └── figures/
        ├── v6_engine_model.png
        ├── solidworks_motor_torque.png
        ├── solidworks_piston_displacement.png
        ├── rod_length_optimization.png
        ├── performance_comparison.png
        └── connecting_rod_von_mises_stress.png
```

## Tools and methods

- SolidWorks 3D modelling and assembly
- SolidWorks Motion
- SolidWorks Simulation / finite-element stress analysis
- MATLAB
- slider-crank kinematics
- numerical differentiation
- parametric design comparison
- jerk and side-thrust evaluation

## Source note

The V6 geometry and dimensions were recreated in SolidWorks using an external tutorial/reference as a modelling basis. The CAD assembly, motion study, stress study, and MATLAB kinematic analysis were carried out on the recreated model.

The public repository is intentionally curated: it includes the MATLAB source and selected engineering results rather than full course reports or incomplete native SolidWorks assemblies.
