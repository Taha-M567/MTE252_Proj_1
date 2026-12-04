# Phase 3
Run MTE252_Phase3.m from MATLAB (Signal Processing Toolbox). The shared `../audio/` folder has all ten input MP3 files. This generates 50 WAV files, five designs A–E, plus an objective envelope correlation CSV. Do not commit generated audio.

A: baseline 8 channels, log spacing, 400 Hz. B: 4 channels. C: 16 channels. D: 200 Hz envelope cutoff. E: linear spacing. All Butterworth.

Four listeners fill the rating CSV (200 rows), scores 1–5, with music clips 4 and 5 using clarity and similarity only. Listen to processed clips before originals and vary order; fill original and comparison ratings separately. Higher listening-effort score means easier listening. Then run MTE252_Phase3_ScoreRatings.m. It produces the evaluation matrix and chooses the fewest-channel design within 0.10 of the highest overall score and both noisy clip scores. Original and comparison ratings need separate analysis for the report. Submit only the chosen output WAVs and a final best-design script, along with inputs and report. MATLAB execution has not yet been verified.
