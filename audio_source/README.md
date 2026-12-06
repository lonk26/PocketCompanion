# Pocket Companion audio

All music and sound effects in this folder are original. They were synthesized
for this project by `tools/generate_audio.ps1` from sine waves and noise. No
samples, loops or third-party audio are used, so the audio can be redistributed
with the game. Credit line (also shown on the in-game Credits screen):

> Music and sound effects: original, synthesized for Pocket Companion

To rebuild the files (the output is identical every time):

```
powershell -ExecutionPolicy Bypass -File tools\generate_audio.ps1
```

All files are 44.1 kHz, 16-bit, mono WAV. Both music files loop seamlessly.

`archive/snd_music_loop_v1_sleepy.wav` is the first, retired room loop. It is kept
only for comparison and is not imported into the game.

Run with `-Preview` to write just the Toy Catch and room themes to `audio_source/preview/`.
Run with `-Only` to rewrite just the named files and leave the others untouched:

```
powershell -ExecutionPolicy Bypass -File tools\generate_audio.ps1 -Only snd_music_toy_dodge,snd_dodge_wall_bounce,snd_dodge_player_hit
```

| File / GameMaker sound asset | Length | Use |
|---|---|---|
| `snd_music_loop`      | 45.71 s | Room theme: soft keys, 84 BPM, D major. Title, menus, care, Toy Catch ready and results screens |
| `snd_music_toy_catch` | 27.43 s | Toy Catch theme: plucks, bass and light percussion, 140 BPM, C major. Plays only during a round |
| `snd_music_toy_dodge` | 24.00 s | Toy Dodge theme: square-wave lead, driving octave bass, four-on-the-floor kick, 160 BPM, A minor. Plays only during a Dodge round |
| `snd_dodge_wall_bounce` | 0.07 s | A Toy Dodge toy bounces off a wall (at most one every 0.07 s) |
| `snd_dodge_player_hit`  | 0.50 s | A toy bumps Mochi and the Dodge round ends |
| `snd_feed_crunch`  | 0.24 s  | Any successful feed |
| `snd_pet_chime`    | 1.00 s  | Successful Pet; also the preview when Sounds is turned on |
| `snd_rest_tone`    | 0.95 s  | Successful Rest |
| `snd_toy_pop`      | 0.10 s  | Each toy caught in Toy Catch |
| `snd_reward_chime` | 1.10 s  | A rewarded Toy Catch round pays out |
| `snd_grow_sting`   | 2.00 s  | Mochi reaches Adult |
