# Vienna 5G System Level Simulator – Interference Region PPP Study

A simulation study using the **Vienna 5G System Level (5GSL) Simulator** in **MATLAB**. It examines how the **interference-region factor** affects a randomly generated cellular network in the **Interference Region PPP** scenario.
The factor is changed from **1.5 (baseline)** to **2.0 (modified)**, and the two runs are compared using **user throughput, wideband SINR, effective SINR and BLER**.

🎥 **Video demonstration:** [Watch on Google Drive](https://drive.google.com/file/d/1Q3P8zdiFElibAnhzrhq0q1o99qLAtPOg/view?usp=drive_link)
📄 **Full report:** [EEE4854.pdf](EEE4854.pdf)

---

## Key results

| Performance measure | Baseline (1.5) | Modified (2.0) | Change |
|---|---:|---:|---:|
| Mean user throughput | 0.3849 Mbps | 0.5479 Mbps | **+42.3 %** |
| Mean wideband SINR | −3.7861 dB | −2.6146 dB | **+1.17 dB** |
| Mean effective SINR | −1.0759 dB | −0.5631 dB | **+0.51 dB** |
| Mean BLER | 0.0140 | 0.0137 | −2.1 % |
| Number of users | 79 | 91 | – |

**Takeaway:** the factor-2.0 run gave higher average throughput and SINR, while BLER barely changed. The two runs used different random (PPP) network layouts, with 79 and 91 users. Because of this, the improvement is specific to these runs and cannot be credited to the interference-region factor alone.

---

## Scenario

In the **Interference Region PPP** scenario, base stations and users are placed randomly using **Poisson Point Processes (PPP)**. An extra **interference region** around the region of interest reduces artificial border effects: without it, users near the edge would see unrealistically little interference.

| Parameter | Value |
|---|---|
| Simulation region | 1000 m × 1000 m × 100 m |
| Macro BS density (PPP) | 7 × 10⁻⁶ BS/m² |
| User density (PPP) | 80 × 10⁻⁶ UE/m² |
| BS / UE transmit power | 40 W / 1 W |
| Antennas | 1 transmit (BS), 1 receive (UE) |
| Transmission mode | LTE downlink, index 4 |
| Simulation time | 1 chunk × 20 slots |
| **Interference-region factor** | **1.5 (baseline) → 2.0 (modified)**, the only parameter changed |

## How the simulator works

```
Scenario definition → Network generation → Simulation → Postprocessing
```

- **Network generation:** PPP base stations and users, plus the interference region
- **Simulation:** scheduling, propagation and interference, evaluated slot by slot
- **Link Quality Model (LQM):** received and interference power give the SINR
- **Link Performance Model (LPM):** maps SINR to BLER and throughput using link-level curves
- **Postprocessing:** `result.showAllPlots` draws the geometry and performance figures

### Execution flow

```
launcherInterferenceRegionPPP.m
  └─ simulate(@scenarios.interferenceRegionPPP, local)
       └─ scenarios.interferenceRegionPPP
            ├─ set time, network, antenna and propagation parameters
            ├─ define the 3-D region of interest
            ├─ generate PPP base stations and users
            ├─ set interferenceRegionFactor (1.5 or 2.0)
            └─ run slots and chunks: scheduling → LQM → LPM
  └─ result.showAllPlots → compare the baseline and modified cases
```

### Key code lines

```matlab
% Launcher: start a local simulation of the scenario
result = simulate(@scenarios.interferenceRegionPPP, ...
                  parameters.setting.SimulationType.local);

% Scenario: simulation length
params.time.numberOfChunks = 1;
params.time.slotsPerChunk  = 20;

% Scenario: controlled parameter
params.regionOfInterest.interferenceRegionFactor = 1.5;   % modified case: 2.0

% Scenario: random (PPP) placement of base stations and users
poissonBS        = parameters.basestation.Poisson2D();
poissonUsersSISO = parameters.user.Poisson2D();

% Show all result plots
result.showAllPlots;
```

---

## Results

Each image shows the baseline case on the left and the modified case on the right.

### Network geometry
Red dots are base stations and blue dots are users. The modified case covers a larger interference region.

![Network geometry](geometry.jpg)

### User throughput (ECCDF)
Mean throughput rose from 0.385 to 0.548 Mbps, but the maximum fell from 6.008 to 3.048 Mbps, so not every user improved.

![User throughput](throughput.jpg)

### User wideband SINR (ECCDF)
Mean SINR improved by 1.17 dB, and the maximum rose from 7.34 to 11.65 dB.

![Wideband SINR](wideband_sinr.jpg)

### Effective SINR (ECCDF)
Mean effective SINR improved by 0.51 dB.

![Effective SINR](effective_sinr.jpg)

### BLER per user
Most users have a BLER close to 0, with a few higher spikes. The mean barely changed (0.0140 → 0.0137).

![BLER](bler.jpg)

### Detailed statistics

| Metric | Baseline (1.5) | Modified (2.0) |
|---|---:|---:|
| Throughput min / max / mean (Mbps) | 0 / 6.008 / 0.3849 | 0 / 3.048 / 0.5479 |
| Wideband SINR min / max / mean (dB) | −9.1692 / 7.3400 / −3.7861 | −9.0317 / 11.6457 / −2.6146 |
| Effective SINR min / max / mean (dB) | −9.1335 / 7.3418 / −1.0759 | −9.0423 / 11.6475 / −0.5631 |
| BLER min / max / mean | 0 / 0.9771 / 0.0140 | 0 / 0.9703 / 0.0137 |
| Run time | ≈ 13.3 s | ≈ 19.0 s |

---

## Discussion

- **Higher SINR led to higher throughput.** When the wanted signal is stronger compared with interference, the LQM reports a higher SINR and the LPM maps it to a higher data rate.
- **The interference-region factor changes the interference seen near the border**, which explains why the SINR distribution shifts.
- **This is not a perfectly controlled experiment.** Each run creates a new random PPP layout (79 vs 91 users), which changes cell association, signal power and interference geometry.
- **Suggested follow-up:** use the same random seed (the same network realisation) for both factor values to isolate the effect of the factor.

---

## Code

| File | Purpose |
|---|---|
| `runInterferenceRegionStudy.m` | **Run this.** Runs both cases, opens all plots, saves them as PNG files and prints a throughput summary |
| `scenarioBaseline.m` | Loads the simulator's Interference Region PPP scenario and sets the factor to **1.5** |
| `scenarioModified.m` | Same scenario with the factor set to **2.0** |

The two scenario files *call* the simulator's built-in `scenarios.interferenceRegionPPP` scenario and then change only the interference-region factor. You never need to edit the simulator's own files.

## Reproducing the study

1. Request the **Vienna 5G System Level Simulator** from TU Wien. It is free under an academic-use licence: <https://www.tuwien.at/etit/tc/vienna-simulators/vienna-5g-simulators/>
2. Copy the three `.m` files from this repository into the simulator's root folder, which is the folder that contains `simulate.m`.
3. Make that folder the current folder in MATLAB and type:
   ```matlab
   runInterferenceRegionStudy
   ```
4. The figures for each case are saved to `results_baseline/` and `results_modified/`.

Results will differ slightly from run to run because the network is generated randomly.

> **Note:** The simulator's own source code is not included in this repository. Its licence does not allow it to be redistributed, in whole or in part. Only this project's scripts, settings and results are published here.

---

## Repository contents

| File | Description |
|---|---|
| `runInterferenceRegionStudy.m` | Main script: runs the baseline and modified cases |
| `scenarioBaseline.m`, `scenarioModified.m` | Scenario settings for factor 1.5 and 2.0 |
| `EEE4854.pdf` | Full technical report |
| `geometry.jpg`, `throughput.jpg`, `wideband_sinr.jpg`, `effective_sinr.jpg`, `bler.jpg` | Result figures: baseline vs modified |

## Acknowledgement

This study uses the **Vienna 5G System Level Simulator** developed by the Institute of Telecommunications, TU Wien:

> M. K. Müller *et al.*, "Flexible multi-node simulation of cellular mobile communications: the Vienna 5G System Level Simulator," *EURASIP Journal on Wireless Communications and Networking*, 2018. doi: [10.1186/s13638-018-1238-7](https://doi.org/10.1186/s13638-018-1238-7)

---

*EEE 4854 – Cellular Communication Lab, Department of Electrical and Electronic Engineering, Islamic University of Technology (IUT)*
