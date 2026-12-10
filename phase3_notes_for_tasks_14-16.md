# MTE 252 Phase 3: notes for Tasks 14–16

`phase3.m` covers only Tasks 10–13. This file has the information and numbers needed for Tasks 14–16, the bonus task and the Phase 3 report.

## 1. What the MATLAB side produces

Run order: `phase1.m` → `phase2.m` (writes `output_phase2/phase2_results.mat`) → `phase3.m`.

- `output_phase3/<name>_ci_out.wav`: processed output for each sound file (16 kHz, mono, normalised to a peak of 1).
- `output_phase3/task10_11_<name>.png`: envelope, carrier and modulated carrier for channel 1 over 50 ms.
- `output_phase3/task13_in_vs_out_<name>.png`: input and output waveforms.

Signal chain:

1. Bandpass bank (Task 5)
2. Full-wave rectifier, `abs` (Task 7)
3. Low-pass envelope filter (Task 8)
4. Carrier `cos(2*pi*fc*t)` for each channel, where fc is the band centre (Task 10)
5. Envelope × carrier (Task 11)
6. Sum of all channels, divided by its maximum absolute value (Task 12)

### Current design (Phase 2 settings in `config.m`)

| Setting | Value |
|---|---|
| Channels `N_CHANNELS` | 8 |
| Range `F_MIN`–`F_MAX` | 100–7950 Hz |
| Spacing `SPACING` | log (centre = geometric mean of band edges) |
| Bandpass filters | IIR Butterworth, `BP_ORDER` = 4 (8th-order bandpass), second-order sections |
| Envelope LPF | IIR Butterworth, `LPF_ORDER` = 4, `LPF_CUTOFF` = 400 Hz |
| Sampling rate | 16 kHz |

| Channel | Band (Hz) | Carrier fc (Hz) |
|---|---|---|
| 1 | 100.0 – 172.8 | 131.5 |
| 2 | 172.8 – 298.6 | 227.2 |
| 3 | 298.6 – 516.0 | 392.5 |
| 4 | 516.0 – 891.6 | 678.3 |
| 5 | 891.6 – 1540.7 | 1172.1 |
| 6 | 1540.7 – 2662.4 | 2025.4 |
| 7 | 2662.4 – 4600.7 | 3499.8 |
| 8 | 4600.7 – 7950.0 | 6047.8 |

### Generating design variants (Tasks 15–16)

Every variant is a `config.m` edit followed by re-running `phase2.m` and `phase3.m`. The settings the current code supports:

| Setting | Options |
|---|---|
| `N_CHANNELS` | any integer (Task 16) |
| `SPACING` | `'log'` or `'linear'` |
| `BP_ORDER` | Butterworth prototype order (2, 4, 6, …) |
| `LPF_CUTOFF` | envelope cutoff in Hz (e.g. 50, 100, 200, 400, 800) |
| `LPF_ORDER` | Butterworth order of the envelope LPF |
| `F_MIN`, `F_MAX` | band range (keep `F_MAX` < 8000 Hz) |

Each run overwrites `output_phase3/`. Copy the folder (e.g. to `output_phase3_N12/`) before running the next variant so the listening test can compare them.

Other filter types (Chebyshev, FIR) and band overlap would need changes to `phase2.m`.

Note: `output_sounds/` has no Phase 1 output for `Child Counting Up to 10 Sound Effect [QwCFl3bMo6o].wav`, so Phases 2–3 currently process only 5 files. Re-run `phase1.m` to include it.

## 2. Exploratory results (already computed)

These numbers came from an earlier exploratory run whose code has since been removed from the project, so treat them as a guide. The filter bank and envelope detector in that run were the same as in `phase2.m` (outputs matched to within 3×10⁻⁵). The run used all 6 recordings, including the child-counting one. Unless stated otherwise, values are means over the 5 speech recordings (Music excluded).

### Objective metrics used

- **STOI-like index (0–1, higher = more intelligible).** A from-scratch version of STOI ([Taal et al., 2011](https://doi.org/10.1109/TASL.2011.2114881)):
    1. Remove the output's processing delay by cross-correlating the smoothed (5 ms) amplitude envelopes of input and output.
    2. Take 25 ms Hann frames every 12.5 ms, and drop frames more than 40 dB below the loudest.
    3. Group the spectrum into 15 one-third-octave bands, 150 Hz – 3.8 kHz.
    4. For each band and each 375 ms (30-frame) segment, scale the output band envelope to the input's energy, clip it at (1 + 10^(15/20)) × input (a −15 dB SDR floor), and take the correlation coefficient with the input envelope.
    5. Average over all bands and segments.

    Sanity checks: identical signal = 1.000; 10 ms-delayed copy = 1.000; white noise ≈ 0.30.
- **Spectral correlation (−1 to 1, higher = closer timbre).** The correlation between the input and output long-term spectra in 19 one-third-octave bands, 100 Hz – 6.3 kHz, in dB. It is unreliable below about 10 channels, because it depends on whether carrier lines happen to fall inside a band.
- **Processing load.** Multiplications per input sample: 5 per second-order section + 1 gain, per filter; + 1 for the AM, per channel.

### Task 15: one factor changed at a time from the Phase 2 design

| Factor | Variant | STOI-like | Spectral corr. | Mult./sample |
|---|---|---|---|---|
| — | Baseline (Phase 2: 8 ch, log, Butterworth 4, LPF 400 Hz) | 0.783 | 0.672 | 264 |
| Spacing | Linear | 0.654 | 0.445 | 264 |
| Spacing | Greenwood (cochlear map) | 0.774 | 0.632 | 264 |
| Overlap | 25 % of band width | 0.771 | 0.645 | 264 |
| Overlap | 50 % of band width | 0.751 | 0.620 | 264 |
| Bandpass | Butterworth order 2 | 0.769 | 0.639 | 184 |
| Bandpass | Butterworth order 6 | 0.768 | 0.678 | 344 |
| Bandpass | Chebyshev I order 4, 1 dB ripple | 0.775 | 0.669 | 264 |
| Bandpass | FIR order 512, Hamming window | 0.811 | 0.675 | 4200 |
| LPF cutoff | 50 Hz | 0.786 | 0.412 | 264 |
| LPF cutoff | 100 Hz | 0.774 | 0.441 | 264 |
| LPF cutoff | 200 Hz | 0.787 | 0.554 | 264 |
| LPF cutoff | 800 Hz | 0.770 | 0.728 | 264 |
| LPF type | Butterworth order 2 | 0.782 | 0.679 | 224 |
| LPF type | FIR order 256 | 0.784 | 0.659 | 2232 |

Observations:

- **Spacing had the biggest effect.** Linear spacing puts all of 100–1081 Hz into one channel, so the first formants share a single carrier.
- **Overlap lowers both metrics.** Neighbouring envelopes become more alike.
- **IIR filter type and order barely matter** (0.768–0.783).
- **The FIR bank wins because of linear phase, not selectivity.**
    - The causal Butterworth bank has very different group delays per channel. In the 10-channel design: 15.1, 9.8, 6.3, 4.1, 2.6, 1.7, 1.1, 0.7, 0.4 and 0.2 ms from channel 1 to channel 10.
    - Running the same IIR bank zero-phase (forward and backward) raised the 10-channel score from 0.823 to 0.857, the FIR level.
    - Zero-phase filtering is non-causal, so it is not usable in a real-time implant. The FIR costs about 13–16× more multiplications.
- **Envelope cutoff moves STOI-like by less than 0.02.** STOI only sees slow (below ~30 Hz) envelope changes. Below about 100 Hz the voice-pitch periodicity is removed; at 400–800 Hz more rectifier harmonics leak through as buzz. The listening test has to judge this.

### Combinations checked (STOI-like, speech mean)

| N | Bandpass | LPF | Spacing | STOI-like | Mult./sample |
|---|---|---|---|---|---|
| 8 | Butterworth 4 | 400 Hz | log | 0.783 | 264 |
| 8 | Butterworth 4 | 200 Hz | log | 0.787 | 264 |
| 8 | Butterworth 2 | 200 Hz | log | 0.776 | 184 |
| 10 | Butterworth 4 | 400 Hz | log | 0.808 | 330 |
| 10 | Butterworth 4 | 200 Hz | log | 0.823 | 330 |
| 10 | Butterworth 2 | 200 Hz | log | 0.810 | 230 |
| 10 | Butterworth 2 | 200 Hz | Greenwood | 0.811 | 230 |
| 12 | Butterworth 4 | 200 Hz | log | 0.814 | 396 |
| 12 | Butterworth 2 | 200 Hz | Greenwood | 0.832 | 276 |
| 10 | FIR 512 | 200 Hz | log | 0.860 | 5250 |

Differences under about 0.01 are smaller than the spread between recordings, so the listening test should break ties.

### Task 16: number of channels

Settings: log spacing, Butterworth 4, LPF 200 Hz.

| N | STOI-like (speech mean) | Mult./sample |
|---|---|---|
| 1 | 0.511 | 33 |
| 2 | 0.598 | 66 |
| 3 | 0.654 | 99 |
| 4 | 0.676 | 132 |
| 6 | 0.742 | 198 |
| 8 | 0.787 | 264 |
| 10 | 0.823 | 330 |
| 12 | 0.814 | 396 |
| 16 | 0.838 | 528 |
| 22 | 0.825 | 726 |

- **Knee at N = 10:** the smallest N within 95 % of the best score.
- **Cost:** 33 multiplications per sample per channel. Going from 10 to 16 channels adds 60 % processing for +0.015.
- **By recording:**
    - Crowded room plateaus at N = 10 (0.823 at 10, 12 and 16).
    - DualVoice keeps rising to N = 16 (0.837 → 0.882), presumably because separating two talkers needs finer spectral detail.
- **Literature agrees:**
    - Implant users plateau at about 6–10 channels ([Friesen et al., 2001](https://dbspl.nl/pubs/2001_JASA.pdf)).
    - Normal-hearing listeners with vocoder simulations keep improving in noise up to about 20 channels ([Shannon, Fu & Galvin, 2004](https://www.cogsci.msu.edu/DSS/2007-2008/Shannon/spectral_channels.pdf)).

### Per-recording results for the best design found

Design: N = 10, log spacing, Butterworth 4, LPF 200 Hz.

| Recording | STOI-like | Spectral corr. |
|---|---|---|
| MaleReading | 0.872 | 0.628 |
| FemaleReading | 0.856 | 0.486 |
| DualVoice | 0.837 | 0.721 |
| CrowdedRoom_BookReading | 0.823 | 0.780 |
| Child counting | 0.729 | 0.732 |
| Music | 0.665 | 0.545 |
| Speech mean | 0.823 | 0.669 |

To produce this design in MATLAB, set `N_CHANNELS = 10` and `LPF_CUTOFF = 200` in `config.m` and re-run `phase2.m` and `phase3.m`.

Band table for that design:

| Ch | Band (Hz) | fc (Hz) |
|---|---|---|
| 1 | 100.0–154.9 | 124.5 |
| 2 | 154.9–239.9 | 192.8 |
| 3 | 239.9–371.6 | 298.6 |
| 4 | 371.6–575.6 | 462.5 |
| 5 | 575.6–891.6 | 716.4 |
| 6 | 891.6–1381.1 | 1109.7 |
| 7 | 1381.1–2139.2 | 1718.9 |
| 8 | 2139.2–3313.6 | 2662.4 |
| 9 | 3313.6–5132.5 | 4123.9 |
| 10 | 5132.5–7950.0 | 6387.8 |

### Points for the report's pros and setbacks

- **Pros of the IIR Butterworth bank:**
    - Cheap: 330 vs 4200 multiplications per sample for FIR.
    - Causal, with low latency (15 ms worst case).
    - Flat passbands.
    - Second-order sections stay numerically stable for the narrow low bands.
    - Log spacing matches the cochlear frequency map.
- **Setbacks:**
    - Non-linear phase smears onsets across channels (about 0.035 STOI-like lost).
    - Only envelopes survive: pitch, voice identity and music are poorly conveyed (music 0.665), and the output sounds robotic.
    - The envelope cutoff is a trade-off between pitch cues and buzz.
    - Wide upper bands hurt child speech (0.729) and competing talkers.
