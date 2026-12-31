# Green hydrogen cost study

What does a tonne of green hydrogen a day cost at seven European sites? One optimisation picks the size of the solar plant, wind turbines, battery, electrolyser, tank and grid connection, together with their operation through a full year of real prices and weather. Built in MATLAB, Simulink and Simscape (R2019b). Based on [MathWorks challenge project 236](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Techno-Economic%20Assessment%20of%20Green%20Hydrogen%20Production).

![Study](results/study.png)

## Main results

Hydrogen cost in EUR per kg, 2023 prices and weather:

| Site | Grid, constant | Grid, flexible | Solar, wind and grid | Off-grid |
|---|---|---|---|---|
| Esbjerg (Denmark) | 7.58 | 7.35 | **5.26** | 5.93 |
| Rotterdam | 8.06 | 7.86 | **5.32** | 6.03 |
| Kristiansand (Norway) | 7.19 | 7.17 | **5.77** | 6.56 |
| Marseille | 8.12 | 7.99 | **6.17** | 7.66 |
| Berlin | 8.03 | 7.82 | **6.31** | 7.16 |
| Budapest | 8.65 | 8.38 | **6.75** | 7.79 |
| Milan | 9.77 | 9.66 | **7.66** | 12.59 |

- **Wind makes hydrogen cheap.** The windy North Sea sites win. Milan, with little wind, is the most expensive.
- **Going off-grid costs 11 to 24% more** at six of the sites, and 64% more in Milan.
- **Store hydrogen, not electricity.** The best plants use a tank and almost never a battery.
- **Grid hydrogen misses the EU limit almost everywhere.** It needs about 53 kWh per kg, so the 3.38 kg CO2 per kg threshold is met only below 0.064 kg CO2 per kWh. With solar and wind, Berlin can use a grid up to 0.30.
- **Biggest cost drivers in Berlin:** electrolyser cost, wind speed and wind turbine cost. A 30% change in any of them moves the result by about 0.4 to 0.6 EUR per kg.

![Sensitivity](results/sensitivity.png)

### Without knowing the future

The optimiser sees the whole year in advance. A real operator does not. The same Berlin plant, run hour by hour:

| Operation | Cost | Hydrogen not delivered |
|---|---|---|
| Perfect foresight | 6.31 | 0% |
| Daily plan, good weather forecast | 6.42 | 0.51% |
| Daily plan, assuming yesterday's weather | 6.45 | 0.90% |
| Simple rule: buy when the tank is low | 6.58 | 0.35% |

Planning saves 2% over the simple rule but misses slightly more deliveries.

## How it works

- `optimise_plant.m` is a linear program with 8 variables per time step plus six sizes. The electrolyser is more efficient at part load, and this is kept in the program exactly as a set of tangents.
- `operate_plant.m` plans 48 hours every midnight with only the prices published by then.
- `plant.slx` repeats the operation in Simscape with a custom electrolyser, heat and cooling, and adds up electricity, water and equipment cost while it runs.

![Operation](results/operation.png)

## Checks

- With a flat electricity price, the optimiser matches a separate one-variable search.
- Over four weeks, Simscape and the planning model agree within 0.6% on hydrogen and 0.01% on total cost.

## Run it

```matlab
run_tests          % all checks, about 1 min
run_operation      % foresight against daily planning, about 1 min
run_study          % seven sites, about 7 min with 2 workers and 16 GB of memory
run_sensitivity    % about 3 min
```

Needed: Simulink, Stateflow (for MATLAB Function blocks), Simscape, Optimization Toolbox and Parallel Computing Toolbox.

## Limits

- Equipment costs, interest rate (7%) and grid fees are assumed and the same everywhere. Real grid fees and taxes differ a lot between countries.
- Surplus electricity is not sold. Selling it would lower the cost.
- 2023 prices were still affected by the energy crisis. One year does not show how results vary.
- The site study uses 2-hour steps. In Berlin this changes the cost by 0.4% against hourly steps.
- Wind comes from a coarse weather model and one generic turbine curve.
- The stored-hydrogen value used for daily planning was tested on the same year. Results change by less than 1% for values from 0.5 to 0.8.
- This uses its own Simscape model. The one supplied with the challenge needs R2021a.

## Data and licence

- Electricity prices: Bundesnetzagentur | [SMARD.de](https://www.smard.de/en), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), rearranged into one table.
- Weather: [NASA POWER](https://power.larc.nasa.gov/) hourly data, obtained from the NASA Langley Research Center (LaRC) POWER Project funded through the NASA Earth Science/Applied Science Program.
- Code: [MIT](LICENSE).
