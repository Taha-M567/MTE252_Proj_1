# MTE 252 cochlear implant signal processing

All scripts require MATLAB with Signal Processing Toolbox. Run the script for the phase you need; the input recordings are shared and resolved relative to the script location.

| Folder | Purpose |
| --- | --- |
| [Phase1](Phase1/) | Preparation: audio reading, mono conversion, resampling, and cosine generation (Task 3). Run `phase_one.m`. |
| [Phase2](Phase2/) | Filter bank and envelope extraction (Tasks 4–9). Run `MTE252_Phase2.m`. |
| [Phase3](Phase3/) | Final synthesis and five-design evaluation (Tasks 10–16 and bonus). Run `MTE252_Phase3.m`, complete listener ratings, then run `MTE252_Phase3_ScoreRatings.m`. See [instructions](Phase3/README.md). |
| [audio](audio/) | Ten original MP3 inputs shared by all phases. |

## Shared audio inputs

Audio names use lowercase `<type>_<topic>.mp3`, with underscores between words. The four original WAV inputs were encoded as MP3; the six newer MP3 inputs retain their original audio data.

| Clip in `audio/` | Content | Original source filename/title |
| --- | --- | --- |
| `speech_house_memories.mp3` | Narration about an old house and memories | `acoustiangel.wav` |
| `speech_world_cup_interview.mp3` | 2018 World Cup interview | `bogenseeber.mp3` |
| `speech_lean_management.mp3` | Speech about lean management | `neilraouf.wav` |
| `music_treasure_island.mp3` | Treasure Island with backing music | `richardfosterpersonal.mp3` |
| `music_canon_in_d_major.mp3` | Pachelbel: Canon in D Major | `Pachelbel - Canon In D Major` |
| `speech_county_fair_interview.mp3` | Child interviewed at a Pennsylvania county fair | `apparently-kid-interviewed-at-pennsylvania-county-fair` |
| `speech_loud_male.mp3` | Loud male speech | `loud male speach` |
| `speech_loud_female.mp3` | Loud female speech | `loud woman speach` |
| `speech_background_noise.mp3` | Speech with background noise | `speach with background noise` |
| `speech_many_voices_noise.mp3` | Speech with multiple background voices | `speach with many voices noise` |


## Outputs

Phase 1 writes processed WAVs beside its script before resampling. Phase 2 uses 16 kHz and displays filter and envelope figures; its archived plots and log are retained in `Phase2/Phase2_Plots/` (historical 32 kHz run, not regenerated here). Phase 3 generates 50 WAVs and CSV metrics under `Phase3/phase3_outputs/`; generated outputs are ignored by Git. The final design is selected after the listening tests.
