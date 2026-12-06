# Pocket Companion: generates the game's original audio as WAV files.
#
# Everything is synthesized from sine waves and noise by this script, so the
# audio is original to this project and free to redistribute with the game.
# Output: 44.1 kHz, 16-bit, mono WAV files in ..\audio_source\, ready to be
# imported into the GameMaker sound assets named after each file.
#
# Usage (from the project folder):
#   powershell -ExecutionPolicy Bypass -File tools\generate_audio.ps1
#   powershell -ExecutionPolicy Bypass -File tools\generate_audio.ps1 -Preview
# The default run writes every game sound to ..\audio_source\, plus the first
# (retired) room loop to ..\audio_source\archive\ for comparison.
# -Preview writes only the two music themes to ..\audio_source\preview\ for
# listening, and leaves the files in audio_source\ untouched.
# -Only writes just the named sounds and leaves every other file untouched:
#   powershell -ExecutionPolicy Bypass -File tools\generate_audio.ps1 -Only snd_music_toy_dodge,snd_dodge_wall_bounce
# The output is the same every time (fixed random seeds).

param([switch]$Preview, [string[]]$Only)

$ErrorActionPreference = 'Stop'
$outDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'audio_source'
if ($Preview) { $outDir = Join-Path $outDir 'preview' }
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

Add-Type -Language CSharp -TypeDefinition @'
using System;
using System.IO;

public static class PcSynth
{
    public const int SR = 44100;

    static double MidiHz(double m) { return 440.0 * Math.Pow(2.0, (m - 69.0) / 12.0); }

    // Adds a tone into buf. wave: 0 = soft sine (+ a little 2nd harmonic),
    // 1 = bell (inharmonic partials). Envelope: linear attack, exponential
    // decay with time constant tau, and a linear release over the last
    // 'release' seconds of 'dur'. With wrap = true, samples past the end
    // continue at the start, so a loop stays seamless.
    public static void Tone(float[] buf, double start, double hz, double dur,
                            double attack, double tau, double release,
                            double gain, int wave, bool wrap)
    {
        int s0 = (int)Math.Round(start * SR);
        int n = (int)Math.Round(dur * SR);
        for (int i = 0; i < n; i++)
        {
            double t = (double)i / SR;
            double env = (attack > 0 && t < attack) ? t / attack : 1.0;
            if (tau > 0) env *= Math.Exp(-t / tau);
            if (release > 0 && t > dur - release) env *= Math.Max(0.0, (dur - t) / release);
            double ph = 2.0 * Math.PI * hz * t;
            double v;
            if (wave == 1)
            {
                v = Math.Sin(ph) + 0.35 * Math.Sin(2.76 * ph) * Math.Exp(-t / 0.12)
                  + 0.15 * Math.Sin(5.40 * ph) * Math.Exp(-t / 0.05);
            }
            else
            {
                v = Math.Sin(ph) + 0.12 * Math.Sin(2.0 * ph);
            }
            int idx = s0 + i;
            if (wrap) idx = ((idx % buf.Length) + buf.Length) % buf.Length;
            if (idx < 0 || idx >= buf.Length) continue;
            buf[idx] += (float)(v * env * gain);
        }
    }

    // Subtract the average so the waveform is centred on zero (a constant
    // shift, so loop seams are unaffected)
    public static void RemoveDc(float[] buf)
    {
        double m = 0;
        for (int i = 0; i < buf.Length; i++) m += buf[i];
        m /= buf.Length;
        for (int i = 0; i < buf.Length; i++) buf[i] = (float)(buf[i] - m);
    }

    public static void Normalize(float[] buf, double peak)
    {
        double m = 0;
        for (int i = 0; i < buf.Length; i++) m = Math.Max(m, Math.Abs(buf[i]));
        if (m <= 0) return;
        double k = peak / m;
        for (int i = 0; i < buf.Length; i++) buf[i] = (float)(buf[i] * k);
    }

    // Short fade at both ends so one-shot sounds never click
    public static void EdgeFade(float[] buf, double secs)
    {
        int n = Math.Min(buf.Length / 2, (int)(secs * SR));
        for (int i = 0; i < n; i++)
        {
            double k = (double)i / n;
            buf[i] = (float)(buf[i] * k);
            buf[buf.Length - 1 - i] = (float)(buf[buf.Length - 1 - i] * k);
        }
    }

    public static void WriteWav(string path, float[] buf)
    {
        using (var fs = new FileStream(path, FileMode.Create))
        using (var w = new BinaryWriter(fs))
        {
            int dataBytes = buf.Length * 2;
            w.Write(new char[] { 'R', 'I', 'F', 'F' }); w.Write(36 + dataBytes);
            w.Write(new char[] { 'W', 'A', 'V', 'E' });
            w.Write(new char[] { 'f', 'm', 't', ' ' }); w.Write(16);
            w.Write((short)1); w.Write((short)1); w.Write(SR); w.Write(SR * 2);
            w.Write((short)2); w.Write((short)16);
            w.Write(new char[] { 'd', 'a', 't', 'a' }); w.Write(dataBytes);
            for (int i = 0; i < buf.Length; i++)
            {
                double v = Math.Max(-1.0, Math.Min(1.0, buf[i]));
                w.Write((short)Math.Round(v * 32767.0));
            }
        }
    }

    // Gentle loop: 72 BPM, 8 bars (C - Am - F - G, two bars each) of soft
    // pads, a light bass and a music-box arpeggio. Every note's tail wraps to
    // the start, so the end flows straight back into the beginning.
    public static float[] Music()
    {
        double beat = 60.0 / 72.0;
        int beats = 32;
        float[] buf = new float[(int)Math.Round(beats * beat * SR)];
        int[][] chords = new int[][] {
            new int[] { 60, 64, 67 },   // C
            new int[] { 57, 60, 64 },   // Am
            new int[] { 53, 57, 60 },   // F
            new int[] { 55, 59, 62 }    // G
        };
        // Arpeggio order over the chord: 1 3 5 8 5 3 5 3 (eighth notes)
        int[] arp = new int[] { 0, 1, 2, 3, 2, 1, 2, 1 };

        for (int c = 0; c < 4; c++)
        {
            double cs = c * 8 * beat;
            int[] ch = chords[c];
            // Pad: two slightly detuned voices per note, slow swell
            for (int k = 0; k < 3; k++)
            {
                double hz = MidiHz(ch[k]);
                Tone(buf, cs, hz * 0.9985, 8 * beat + 1.6, 1.4, 0, 1.6, 0.050, 0, true);
                Tone(buf, cs, hz * 1.0015, 8 * beat + 1.6, 1.4, 0, 1.6, 0.050, 0, true);
            }
            // Bass on beats 1 and 5 of the chord
            for (int b = 0; b < 2; b++)
            {
                Tone(buf, cs + b * 4 * beat, MidiHz(ch[0] - 24), 3.2, 0.02, 1.4, 0.4, 0.22, 0, true);
            }
            // Music-box arpeggio, one octave up, softer in the second bar
            for (int e = 0; e < 16; e++)
            {
                int step = arp[e % 8];
                int note = (step == 3) ? ch[0] + 12 : ch[step];
                double g = (e < 8) ? 0.11 : 0.085;
                Tone(buf, cs + e * beat / 2, MidiHz(note + 12), 1.8, 0.004, 0.40, 0.2, g, 1, true);
            }
        }
        Normalize(buf, 0.55);
        return buf;
    }

    // ------------------------------------------------------------------
    // Instruments for the music themes
    // ------------------------------------------------------------------

    static int Wrap(int idx, int len) { return ((idx % len) + len) % len; }

    // Mellow electric-piano-like note: a few slightly stretched partials,
    // higher partials and higher notes fade faster, and a soft damper at the
    // end of 'dur'. Tails wrap around so the loop stays seamless.
    public static void Keys(float[] buf, double start, int midi, double dur, double gain)
    {
        double f = MidiHz(midi);
        double baseTau = 1.5 * Math.Pow(2.0, -(midi - 60) / 24.0);
        int s0 = (int)Math.Round(start * SR);
        int n = (int)((dur + 0.7) * SR);
        for (int p = 1; p <= 6; p++)
        {
            double fp = f * p * Math.Sqrt(1.0 + 0.0003 * p * p);
            if (fp > 9000) break;
            double ap = 1.0 / Math.Pow(p, 1.8);
            double taup = baseTau / (1.0 + 0.7 * (p - 1));
            for (int i = 0; i < n; i++)
            {
                double t = (double)i / SR;
                double env = Math.Min(1.0, t / 0.006) * Math.Exp(-t / taup);
                if (t > dur) env *= Math.Exp(-(t - dur) / 0.12);
                double v = Math.Sin(2 * Math.PI * fp * t);
                if (p == 1) v = 0.5 * v + 0.5 * Math.Sin(2 * Math.PI * fp * 1.0008 * t);  // soft chorus
                buf[Wrap(s0 + i, buf.Length)] += (float)(v * ap * env * gain);
            }
        }
    }

    // Plucked string (Karplus-Strong): bright attack that softens quickly
    public static void Pluck(float[] buf, double start, int midi, double dur, double gain, double brightness, int seed)
    {
        var rnd = new Random(seed);
        int period = Math.Max(2, (int)Math.Round(SR / MidiHz(midi)));
        double[] ring = new double[period];
        double lp = 0;
        for (int i = 0; i < period; i++)
        {
            lp += brightness * ((rnd.NextDouble() * 2 - 1) - lp);
            ring[i] = lp;
        }
        int s0 = (int)Math.Round(start * SR);
        int n = (int)((dur + 0.15) * SR);
        int pos = 0;
        for (int i = 0; i < n; i++)
        {
            double t = (double)i / SR;
            int next = (pos + 1) % period;
            double v = ring[pos];
            ring[pos] = 0.4985 * (ring[pos] + ring[next]);
            pos = next;
            double env = (t > dur) ? Math.Exp(-(t - dur) / 0.04) : 1.0;
            buf[Wrap(s0 + i, buf.Length)] += (float)(v * env * gain);
        }
    }

    // Short round bass note (sine with a touch of 2nd harmonic)
    public static void Bass(float[] buf, double start, int midi, double dur, double gain)
    {
        double f = MidiHz(midi);
        int s0 = (int)Math.Round(start * SR);
        int n = (int)((dur + 0.05) * SR);
        for (int i = 0; i < n; i++)
        {
            double t = (double)i / SR;
            double env = Math.Min(1.0, t / 0.004) * Math.Exp(-t / 0.22);
            if (t > dur) env *= Math.Max(0.0, 1.0 - (t - dur) / 0.05);
            double v = Math.Sin(2 * Math.PI * f * t) + 0.25 * Math.Sin(4 * Math.PI * f * t);
            buf[Wrap(s0 + i, buf.Length)] += (float)(v * env * gain);
        }
    }

    public static void Kick(float[] buf, double start, double gain)
    {
        int s0 = (int)Math.Round(start * SR);
        double ph = 0;
        for (int i = 0; i < (int)(0.16 * SR); i++)
        {
            double t = (double)i / SR;
            double hz = 48 + 70 * Math.Exp(-t / 0.03);
            ph += 2 * Math.PI * hz / SR;
            double env = Math.Min(1.0, t / 0.002) * Math.Exp(-t / 0.07);
            buf[Wrap(s0 + i, buf.Length)] += (float)(Math.Sin(ph) * env * gain);
        }
    }

    // Noise hits: 'tone' 0 = tick/hat (bright, very short), 1 = soft clap
    public static void Noise(float[] buf, double start, int kind, double gain, int seed)
    {
        var rnd = new Random(seed);
        int s0 = (int)Math.Round(start * SR);
        double len = (kind == 0) ? 0.05 : 0.14;
        double lp = 0, prev = 0;
        for (int i = 0; i < (int)(len * SR); i++)
        {
            double t = (double)i / SR;
            double x = rnd.NextDouble() * 2 - 1;
            double v;
            double env;
            if (kind == 0)
            {
                v = x - prev; prev = x;                     // high-pass: crisp tick
                env = Math.Exp(-t / 0.010);
            }
            else
            {
                lp += 0.45 * (x - lp);
                v = lp - prev * 0.85; prev = lp;            // mid band: soft clap
                env = Math.Exp(-t / 0.035) * (t < 0.012 ? (0.6 + 0.4 * Math.Cos(t * 800)) : 1.0);
            }
            buf[Wrap(s0 + i, buf.Length)] += (float)(v * env * gain);
        }
    }

    // Simple mono reverb (four damped combs and two all-passes). The dry loop
    // is processed twice in a row and the second pass is kept, so the reverb
    // tail from the end of the loop is already present at its start.
    public static float[] LoopReverb(float[] dry, double wet, double size, double feedback)
    {
        int L = dry.Length;
        float[] x = new float[2 * L];
        Array.Copy(dry, 0, x, 0, L);
        Array.Copy(dry, 0, x, L, L);
        int[] combLen = { 1116, 1188, 1277, 1356 };
        int[] apLen = { 556, 441 };
        double[][] comb = new double[4][];
        int[] cPos = new int[4];
        double[] cLp = new double[4];
        for (int c = 0; c < 4; c++) comb[c] = new double[(int)(combLen[c] * size)];
        double[][] ap = new double[2][];
        int[] aPos = new int[2];
        for (int a = 0; a < 2; a++) ap[a] = new double[apLen[a]];
        float[] outBuf = new float[L];
        for (int i = 0; i < 2 * L; i++)
        {
            double input = x[i] * 0.25;
            double sum = 0;
            for (int c = 0; c < 4; c++)
            {
                double y = comb[c][cPos[c]];
                cLp[c] = y * 0.6 + cLp[c] * 0.4;            // damping
                comb[c][cPos[c]] = input + cLp[c] * feedback;
                cPos[c] = (cPos[c] + 1) % comb[c].Length;
                sum += y;
            }
            for (int a = 0; a < 2; a++)
            {
                double b = ap[a][aPos[a]];
                double y = -sum + b;
                ap[a][aPos[a]] = sum + b * 0.5;
                aPos[a] = (aPos[a] + 1) % ap[a].Length;
                sum = y;
            }
            if (i >= L) outBuf[i - L] = (float)(x[i] + wet * sum);
        }
        return outBuf;
    }

    // ------------------------------------------------------------------
    // Room theme: original tune for Mochi. 84 BPM, 16 bars in D major.
    // A short curious motif (a leap up, a step back, a held high note)
    // returns four times, changed a little each time, with open bars
    // between phrases. Soft keys, a light left hand and room reverb.
    // ------------------------------------------------------------------
    public static float[] RoomTheme()
    {
        double beat = 60.0 / 84.0;
        double bar = 4 * beat;
        float[] buf = new float[(int)Math.Round(16 * bar * SR)];

        // Chord per two bars: D  Bm  G  A  G  D  Em  A (roots for the left hand)
        int[] roots = { 50, 47, 43, 45, 43, 50, 52, 45 };
        int[][] tones = {
            new int[] { 57, 62, 66 }, new int[] { 54, 59, 62 }, new int[] { 55, 59, 62 }, new int[] { 57, 61, 64 },
            new int[] { 55, 59, 62 }, new int[] { 57, 62, 66 }, new int[] { 55, 59, 64 }, new int[] { 57, 61, 64 }
        };
        for (int c = 0; c < 8; c++)
        {
            double cs = c * 2 * bar;
            // Left hand: low note, then two quiet chord tones, with space
            Keys(buf, cs, roots[c], 2.6 * beat, 0.16);
            Keys(buf, cs + 1.5 * beat, tones[c][1], 1.2 * beat, 0.07);
            Keys(buf, cs + 2.5 * beat, tones[c][2], 1.2 * beat, 0.06);
            Keys(buf, cs + bar, roots[c] + 12, 1.8 * beat, 0.09);
            Keys(buf, cs + bar + 2 * beat, tones[c][0], 1.5 * beat, 0.06);
        }

        // Melody: { bar, beat, midi, length in beats }
        double[][] mel = {
            // Phrase 1 (D): the motif
            new double[] { 0, 0.0, 69, 0.5 }, new double[] { 0, 0.5, 74, 0.5 }, new double[] { 0, 1.0, 73, 0.5 },
            new double[] { 0, 1.5, 69, 0.5 }, new double[] { 0, 2.0, 78, 2.5 },
            // Phrase 2 (Bm): a gentle answer, then an open bar
            new double[] { 2, 0.0, 76, 0.5 }, new double[] { 2, 0.5, 74, 0.5 }, new double[] { 2, 1.0, 71, 1.0 },
            new double[] { 2, 2.0, 74, 2.5 },
            // Phrase 3 (G): motif again, the C# over G gives a curious lift
            new double[] { 4, 0.0, 71, 0.5 }, new double[] { 4, 0.5, 74, 0.5 }, new double[] { 4, 1.0, 73, 0.5 },
            new double[] { 4, 1.5, 71, 0.5 }, new double[] { 4, 2.0, 79, 2.5 },
            // Phrase 4 (A): falling answer with a little skip
            new double[] { 6, 0.0, 78, 0.5 }, new double[] { 6, 0.5, 76, 0.5 }, new double[] { 6, 1.0, 73, 0.5 },
            new double[] { 6, 1.5, 76, 0.5 }, new double[] { 6, 2.0, 69, 2.0 },
            new double[] { 7, 3.0, 73, 0.5 },
            // Phrase 5 (G): motif climbs higher this time
            new double[] { 8, 0.0, 69, 0.5 }, new double[] { 8, 0.5, 74, 0.5 }, new double[] { 8, 1.0, 76, 0.5 },
            new double[] { 8, 1.5, 78, 0.5 }, new double[] { 8, 2.0, 83, 1.5 }, new double[] { 8, 3.5, 81, 1.5 },
            // Phrase 6 (D): settles, then two playful staccato notes
            new double[] { 10, 0.0, 78, 1.0 }, new double[] { 10, 1.0, 76, 0.5 }, new double[] { 10, 1.5, 74, 0.5 },
            new double[] { 10, 2.0, 69, 1.5 },
            new double[] { 11, 2.0, 74, 0.25 }, new double[] { 11, 2.5, 76, 0.25 },
            // Phrase 7 (Em): motif turned upside down
            new double[] { 12, 0.0, 79, 0.5 }, new double[] { 12, 0.5, 74, 0.5 }, new double[] { 12, 1.0, 76, 0.5 },
            new double[] { 12, 1.5, 79, 0.5 }, new double[] { 12, 2.0, 71, 2.5 },
            // Phrase 8 (A): question that leads back to the start
            new double[] { 14, 0.0, 73, 0.5 }, new double[] { 14, 0.5, 74, 0.5 }, new double[] { 14, 1.0, 76, 1.0 },
            new double[] { 14, 2.0, 73, 2.0 },
            new double[] { 15, 3.0, 64, 0.5 }, new double[] { 15, 3.5, 66, 0.5 }
        };
        foreach (double[] m in mel)
        {
            Keys(buf, m[0] * bar + m[1] * beat, (int)m[2], m[3] * beat, 0.24);
        }

        // A soft high "sparkle" in two of the open bars
        Keys(buf, 3 * bar + 2.0 * beat, 90, 0.5 * beat, 0.035);
        Keys(buf, 11 * bar + 0.5 * beat, 93, 0.5 * beat, 0.03);

        float[] wet = LoopReverb(buf, 0.9, 1.15, 0.80);
        RemoveDc(wet);
        Normalize(wet, 0.55);
        return wet;
    }

    // ------------------------------------------------------------------
    // Toy Catch theme: 140 BPM, 16 bars in C major. The melody starts on
    // the first beat. Plucks, a bouncy bass, a soft kick, ticks and claps.
    // Kept in the middle register and fairly sparse on top so the catch pop
    // and reward chime cut through.
    // ------------------------------------------------------------------
    public static float[] ToyTheme()
    {
        double beat = 60.0 / 140.0;
        double bar = 4 * beat;
        float[] buf = new float[(int)Math.Round(16 * bar * SR)];

        int[] roots = { 48, 53, 55, 48, 57, 53, 55, 55, 48, 53, 55, 48, 53, 55, 48, 48 };   // C F G C Am F G G ...
        int seed = 100;
        for (int b = 0; b < 16; b++)
        {
            double bs = b * bar;
            int r = roots[b] - 12;
            // Bouncy bass: root, fifth, octave, fifth
            int[] steps = { 0, 7, 12, 7 };
            for (int k = 0; k < 4; k++)
            {
                Bass(buf, bs + k * beat, r + steps[k], 0.38 * beat, 0.30);
            }
            // Drums: kick on 1 and 3, clap on 2 and 4, ticks on the off-beats
            Kick(buf, bs, 0.55);
            Kick(buf, bs + 2 * beat, 0.45);
            Noise(buf, bs + beat, 1, 0.22, seed++);
            Noise(buf, bs + 3 * beat, 1, 0.22, seed++);
            for (int k = 0; k < 4; k++)
            {
                Noise(buf, bs + (k + 0.5) * beat, 0, 0.10, seed++);
            }
            // Light chord stabs on the "and" of 2 and 4
            int[] triad = (roots[b] == 57) ? new int[] { 60, 64, 69 } :
                          (roots[b] == 53) ? new int[] { 60, 65, 69 } :
                          (roots[b] == 55) ? new int[] { 59, 62, 67 } : new int[] { 60, 64, 67 };
            foreach (int note in triad)
            {
                Pluck(buf, bs + 1.5 * beat, note, 0.2 * beat, 0.07, 0.35, seed++);
                Pluck(buf, bs + 3.5 * beat, note, 0.2 * beat, 0.07, 0.35, seed++);
            }
        }

        // Melody: { bar, beat, midi, length in beats }
        double[][] mel = {
            new double[] { 0, 0.0, 72, 0.5 }, new double[] { 0, 0.5, 76, 0.5 }, new double[] { 0, 1.0, 79, 1.0 },
            new double[] { 0, 2.0, 84, 0.5 }, new double[] { 0, 2.5, 79, 0.5 }, new double[] { 0, 3.0, 76, 1.0 },
            new double[] { 1, 0.0, 77, 0.5 }, new double[] { 1, 0.5, 81, 0.5 }, new double[] { 1, 1.0, 84, 0.5 },
            new double[] { 1, 1.5, 81, 0.5 }, new double[] { 1, 2.0, 77, 1.0 }, new double[] { 1, 3.5, 76, 0.5 },
            new double[] { 2, 0.0, 74, 0.5 }, new double[] { 2, 0.5, 79, 0.5 }, new double[] { 2, 1.0, 83, 1.0 },
            new double[] { 2, 2.0, 86, 0.5 }, new double[] { 2, 2.5, 83, 0.5 }, new double[] { 2, 3.0, 79, 1.0 },
            new double[] { 3, 0.0, 84, 1.0 }, new double[] { 3, 1.0, 79, 0.5 }, new double[] { 3, 1.5, 76, 0.5 },
            new double[] { 3, 2.0, 72, 1.0 }, new double[] { 3, 3.5, 79, 0.5 },
            new double[] { 4, 0.0, 81, 0.5 }, new double[] { 4, 0.5, 84, 0.5 }, new double[] { 4, 1.0, 81, 0.5 },
            new double[] { 4, 1.5, 76, 0.5 }, new double[] { 4, 2.0, 72, 0.5 }, new double[] { 4, 2.5, 76, 0.5 },
            new double[] { 4, 3.0, 81, 1.0 },
            new double[] { 5, 0.0, 77, 0.5 }, new double[] { 5, 0.5, 81, 0.5 }, new double[] { 5, 1.0, 84, 0.5 },
            new double[] { 5, 1.5, 86, 0.5 }, new double[] { 5, 2.0, 88, 1.0 }, new double[] { 5, 3.0, 84, 0.5 },
            new double[] { 5, 3.5, 81, 0.5 },
            new double[] { 6, 0.0, 79, 0.5 }, new double[] { 6, 0.5, 83, 0.5 }, new double[] { 6, 1.0, 86, 0.5 },
            new double[] { 6, 1.5, 83, 0.5 }, new double[] { 6, 2.0, 79, 0.5 }, new double[] { 6, 2.5, 74, 0.5 },
            new double[] { 6, 3.0, 79, 0.5 }, new double[] { 6, 3.5, 83, 0.5 },
            new double[] { 7, 0.0, 86, 1.5 }, new double[] { 7, 3.0, 74, 0.5 }, new double[] { 7, 3.5, 79, 0.5 },
            // Second half: same start, then a new ending
            new double[] { 8, 0.0, 72, 0.5 }, new double[] { 8, 0.5, 76, 0.5 }, new double[] { 8, 1.0, 79, 1.0 },
            new double[] { 8, 2.0, 84, 0.5 }, new double[] { 8, 2.5, 79, 0.5 }, new double[] { 8, 3.0, 76, 1.0 },
            new double[] { 9, 0.0, 77, 0.5 }, new double[] { 9, 0.5, 81, 0.5 }, new double[] { 9, 1.0, 84, 0.5 },
            new double[] { 9, 1.5, 89, 1.5 }, new double[] { 9, 3.5, 88, 0.5 },
            new double[] { 10, 0.0, 86, 0.5 }, new double[] { 10, 0.5, 83, 0.5 }, new double[] { 10, 1.0, 79, 1.0 },
            new double[] { 10, 2.0, 86, 0.5 }, new double[] { 10, 2.5, 88, 0.5 }, new double[] { 10, 3.0, 86, 1.0 },
            new double[] { 11, 0.0, 84, 1.0 }, new double[] { 11, 1.0, 88, 0.5 }, new double[] { 11, 1.5, 84, 0.5 },
            new double[] { 11, 2.0, 79, 1.0 }, new double[] { 11, 3.5, 76, 0.5 },
            new double[] { 12, 0.0, 81, 0.5 }, new double[] { 12, 0.5, 77, 0.5 }, new double[] { 12, 1.0, 72, 0.5 },
            new double[] { 12, 1.5, 77, 0.5 }, new double[] { 12, 2.0, 81, 0.5 }, new double[] { 12, 2.5, 84, 0.5 },
            new double[] { 12, 3.0, 89, 1.0 },
            new double[] { 13, 0.0, 88, 0.5 }, new double[] { 13, 0.5, 86, 0.5 }, new double[] { 13, 1.0, 83, 0.5 },
            new double[] { 13, 1.5, 79, 0.5 }, new double[] { 13, 2.0, 86, 1.0 }, new double[] { 13, 3.0, 83, 0.5 },
            new double[] { 13, 3.5, 86, 0.5 },
            new double[] { 14, 0.0, 88, 0.5 }, new double[] { 14, 0.5, 84, 0.5 }, new double[] { 14, 1.0, 79, 0.5 },
            new double[] { 14, 1.5, 76, 0.5 }, new double[] { 14, 2.0, 72, 1.0 }, new double[] { 14, 3.0, 76, 0.5 },
            new double[] { 14, 3.5, 79, 0.5 },
            new double[] { 15, 0.0, 84, 1.0 }, new double[] { 15, 2.0, 79, 0.5 }, new double[] { 15, 3.0, 74, 0.5 },
            new double[] { 15, 3.5, 71, 0.5 }
        };
        foreach (double[] m in mel)
        {
            Pluck(buf, m[0] * bar + m[1] * beat, (int)m[2], m[3] * beat * 0.9, 0.30, 0.55, seed++);
        }

        float[] wet = LoopReverb(buf, 0.35, 0.8, 0.70);
        RemoveDc(wet);
        Normalize(wet, 0.55);
        return wet;
    }

    public static float[] Crunch()
    {
        var rnd = new Random(1234);
        float[] buf = new float[(int)(0.24 * SR)];
        double[] starts = { 0.0, 0.065, 0.125 };
        double[] gains = { 1.0, 0.8, 0.6 };
        for (int b = 0; b < 3; b++)
        {
            int s0 = (int)(starts[b] * SR);
            double lp = 0, prevLp = 0;
            for (int i = 0; i < (int)(0.07 * SR) && s0 + i < buf.Length; i++)
            {
                double t = (double)i / SR;
                double noise = rnd.NextDouble() * 2 - 1;
                lp += 0.35 * (noise - lp);           // low-pass
                double band = lp - prevLp * 0.92;    // then a gentle high-pass
                prevLp = lp;
                double env = Math.Min(1.0, t / 0.002) * Math.Exp(-t / 0.018);
                buf[s0 + i] += (float)(band * env * gains[b]);
            }
        }
        Normalize(buf, 0.75);
        EdgeFade(buf, 0.003);
        return buf;
    }

    public static float[] PetChime()
    {
        float[] buf = new float[(int)(1.0 * SR)];
        Tone(buf, 0.00, MidiHz(81), 0.9, 0.003, 0.35, 0.1, 0.6, 1, false);  // A5
        Tone(buf, 0.12, MidiHz(88), 0.85, 0.003, 0.40, 0.1, 0.5, 1, false); // E6
        Normalize(buf, 0.7);
        EdgeFade(buf, 0.005);
        return buf;
    }

    public static float[] RestTone()
    {
        float[] buf = new float[(int)(0.95 * SR)];
        double ph = 0;
        for (int i = 0; i < buf.Length; i++)
        {
            double t = (double)i / SR;
            double hz = 440.0 * Math.Pow(294.0 / 440.0, Math.Min(1.0, t / 0.8)); // slow slide down
            hz *= 1.0 + 0.006 * Math.Sin(2 * Math.PI * 4.5 * t);                  // gentle wobble
            ph += 2 * Math.PI * hz / SR;
            double env = Math.Min(1.0, t / 0.08) * Math.Max(0.0, 1.0 - t / 0.95);
            buf[i] = (float)((Math.Sin(ph) + 0.3 * Math.Sin(ph * 0.5)) * env);
        }
        Normalize(buf, 0.6);
        EdgeFade(buf, 0.005);
        return buf;
    }

    public static float[] Pop()
    {
        float[] buf = new float[(int)(0.10 * SR)];
        double ph = 0;
        for (int i = 0; i < buf.Length; i++)
        {
            double t = (double)i / SR;
            double hz = 500.0 * Math.Pow(2.2, Math.Min(1.0, t / 0.05));   // quick upward bloop
            ph += 2 * Math.PI * hz / SR;
            double env = Math.Min(1.0, t / 0.002) * Math.Exp(-t / 0.025);
            buf[i] = (float)(Math.Sin(ph) * env);
        }
        Normalize(buf, 0.7);
        EdgeFade(buf, 0.002);
        return buf;
    }

    public static float[] RewardChime()
    {
        float[] buf = new float[(int)(1.1 * SR)];
        int[] notes = { 84, 88, 91, 96 };   // C6 E6 G6 C7
        for (int k = 0; k < 4; k++)
        {
            double dur = (k == 3) ? 0.85 : 0.5;
            Tone(buf, k * 0.07, MidiHz(notes[k]), dur, 0.003, (k == 3) ? 0.35 : 0.18, 0.08, 0.5, 1, false);
        }
        Normalize(buf, 0.75);
        EdgeFade(buf, 0.005);
        return buf;
    }

    public static float[] GrowSting()
    {
        float[] buf = new float[(int)(2.0 * SR)];
        int[] rise = { 72, 76, 79 };       // C5 E5 G5
        for (int k = 0; k < 3; k++)
        {
            Tone(buf, k * 0.12, MidiHz(rise[k]), 0.5, 0.004, 0.2, 0.1, 0.45, 1, false);
        }
        int[] chord = { 72, 76, 79, 84 };  // C major, held
        for (int k = 0; k < 4; k++)
        {
            Tone(buf, 0.38, MidiHz(chord[k]), 1.6, 0.03, 0.9, 0.5, 0.22, 0, false);
        }
        int[] sparkle = { 96, 100, 103 };  // C7 E7 G7
        for (int k = 0; k < 3; k++)
        {
            Tone(buf, 0.42 + k * 0.06, MidiHz(sparkle[k]), 0.5, 0.002, 0.12, 0.05, 0.18, 1, false);
        }
        Normalize(buf, 0.8);
        EdgeFade(buf, 0.005);
        return buf;
    }

    // ------------------------------------------------------------------
    // Toy Dodge
    // ------------------------------------------------------------------

    // Arcade-style lead: a soft square wave (odd harmonics 1-9 at 1/n, so it
    // stays mellow and band-limited) with a light vibrato that fades in.
    public static void Chip(float[] buf, double start, int midi, double dur, double gain)
    {
        double f = MidiHz(midi);
        int s0 = (int)Math.Round(start * SR);
        int n = (int)((dur + 0.06) * SR);
        double ph = 0;
        for (int i = 0; i < n; i++)
        {
            double t = (double)i / SR;
            double vib = 1.0 + 0.004 * Math.Sin(2 * Math.PI * 6.0 * t) * Math.Min(1.0, t / 0.15);
            ph += 2 * Math.PI * f * vib / SR;
            double v = 0;
            for (int h = 1; h <= 9; h += 2)
            {
                if (f * h > 8000) break;
                v += Math.Sin(h * ph) / h;
            }
            double env = Math.Min(1.0, t / 0.005) * (0.75 + 0.25 * Math.Exp(-t / 0.08));
            if (t > dur) env *= Math.Max(0.0, 1.0 - (t - dur) / 0.06);
            buf[Wrap(s0 + i, buf.Length)] += (float)(v * env * gain);
        }
    }

    // Toy Dodge theme: 160 BPM, 16 bars in A minor (Am F C G, Am F Dm E).
    // Kick on every beat, driving octave bass and the lead all start on the
    // first beat, so the round has momentum straight away. The lead sits in
    // the middle register with gaps, leaving room for the bounce and hit
    // sounds. Every note and the reverb wrap around, so the loop is seamless.
    public static float[] DodgeTheme()
    {
        double beat = 60.0 / 160.0;
        double bar = 4 * beat;
        float[] buf = new float[(int)Math.Round(16 * bar * SR)];

        int[] roots = { 45, 45, 41, 41, 48, 48, 43, 43, 45, 45, 41, 41, 50, 50, 40, 40 };
        int seed = 500;
        for (int b = 0; b < 16; b++)
        {
            double bs = b * bar;
            int r = roots[b] - 12;
            // Driving bass: eighth notes, root and octave
            for (int k = 0; k < 8; k++)
            {
                Bass(buf, bs + k * beat / 2, r + ((k % 2 == 1) ? 12 : 0), 0.42 * beat, 0.24);
            }
            // Drums: four-on-the-floor kick, clap on 2 and 4, off-beat ticks,
            // and a short tick fill at the end of every fourth bar
            for (int k = 0; k < 4; k++)
            {
                Kick(buf, bs + k * beat, (k % 2 == 0) ? 0.55 : 0.45);
                Noise(buf, bs + (k + 0.5) * beat, 0, 0.10, seed++);
            }
            Noise(buf, bs + beat, 1, 0.24, seed++);
            Noise(buf, bs + 3 * beat, 1, 0.24, seed++);
            if (b % 4 == 3)
            {
                Noise(buf, bs + 3.25 * beat, 0, 0.08, seed++);
                Noise(buf, bs + 3.75 * beat, 0, 0.08, seed++);
            }
            // Chord stabs on the "and" of 2 and 4
            int[] triad;
            switch (roots[b])
            {
                case 41: triad = new int[] { 57, 60, 65 }; break;   // F
                case 48: triad = new int[] { 55, 60, 64 }; break;   // C
                case 43: triad = new int[] { 55, 59, 62 }; break;   // G
                case 50: triad = new int[] { 57, 62, 65 }; break;   // Dm
                case 40: triad = new int[] { 56, 59, 64 }; break;   // E (G# leads home)
                default: triad = new int[] { 57, 60, 64 }; break;   // Am
            }
            foreach (int note in triad)
            {
                Pluck(buf, bs + 1.5 * beat, note, 0.25 * beat, 0.06, 0.4, seed++);
                Pluck(buf, bs + 3.5 * beat, note, 0.25 * beat, 0.06, 0.4, seed++);
            }
        }

        // Lead melody: { bar, beat, midi, length in beats }
        double[][] mel = {
            new double[] { 0, 0.0, 76, 0.5 }, new double[] { 0, 0.5, 76, 0.5 }, new double[] { 0, 1.0, 72, 0.5 },
            new double[] { 0, 1.5, 76, 0.5 }, new double[] { 0, 2.0, 79, 1.0 }, new double[] { 0, 3.0, 76, 0.5 },
            new double[] { 0, 3.5, 74, 0.5 },
            new double[] { 1, 0.0, 72, 0.5 }, new double[] { 1, 0.5, 74, 0.5 }, new double[] { 1, 1.0, 76, 1.5 },
            new double[] { 1, 3.0, 69, 0.5 }, new double[] { 1, 3.5, 72, 0.5 },
            new double[] { 2, 0.0, 77, 0.5 }, new double[] { 2, 0.5, 77, 0.5 }, new double[] { 2, 1.0, 72, 0.5 },
            new double[] { 2, 1.5, 77, 0.5 }, new double[] { 2, 2.0, 81, 1.0 }, new double[] { 2, 3.0, 79, 0.5 },
            new double[] { 2, 3.5, 77, 0.5 },
            new double[] { 3, 0.0, 76, 0.5 }, new double[] { 3, 0.5, 77, 0.5 }, new double[] { 3, 1.0, 79, 1.5 },
            new double[] { 3, 3.0, 72, 0.5 }, new double[] { 3, 3.5, 74, 0.5 },
            new double[] { 4, 0.0, 79, 0.5 }, new double[] { 4, 0.5, 79, 0.5 }, new double[] { 4, 1.0, 76, 0.5 },
            new double[] { 4, 1.5, 79, 0.5 }, new double[] { 4, 2.0, 84, 1.0 }, new double[] { 4, 3.0, 83, 0.5 },
            new double[] { 4, 3.5, 81, 0.5 },
            new double[] { 5, 0.0, 79, 0.5 }, new double[] { 5, 0.5, 76, 0.5 }, new double[] { 5, 1.0, 72, 1.5 },
            new double[] { 5, 3.0, 74, 0.5 }, new double[] { 5, 3.5, 76, 0.5 },
            new double[] { 6, 0.0, 79, 1.0 }, new double[] { 6, 1.0, 74, 0.5 }, new double[] { 6, 1.5, 79, 0.5 },
            new double[] { 6, 2.0, 83, 0.5 }, new double[] { 6, 2.5, 81, 0.5 }, new double[] { 6, 3.0, 79, 0.5 },
            new double[] { 6, 3.5, 74, 0.5 },
            new double[] { 7, 0.0, 71, 0.5 }, new double[] { 7, 0.5, 74, 0.5 }, new double[] { 7, 1.0, 79, 0.5 },
            new double[] { 7, 1.5, 83, 0.5 }, new double[] { 7, 2.0, 86, 1.5 },
            new double[] { 8, 0.0, 81, 0.5 }, new double[] { 8, 0.5, 84, 0.5 }, new double[] { 8, 1.0, 81, 0.5 },
            new double[] { 8, 1.5, 76, 0.5 }, new double[] { 8, 2.0, 72, 0.5 }, new double[] { 8, 2.5, 76, 0.5 },
            new double[] { 8, 3.0, 81, 1.0 },
            new double[] { 9, 0.0, 83, 0.5 }, new double[] { 9, 0.5, 84, 0.5 }, new double[] { 9, 1.0, 83, 0.5 },
            new double[] { 9, 1.5, 81, 0.5 }, new double[] { 9, 2.0, 76, 1.5 }, new double[] { 9, 3.5, 76, 0.5 },
            new double[] { 10, 0.0, 77, 0.5 }, new double[] { 10, 0.5, 81, 0.5 }, new double[] { 10, 1.0, 84, 0.5 },
            new double[] { 10, 1.5, 81, 0.5 }, new double[] { 10, 2.0, 77, 0.5 }, new double[] { 10, 2.5, 72, 0.5 },
            new double[] { 10, 3.0, 77, 1.0 },
            new double[] { 11, 0.0, 79, 0.5 }, new double[] { 11, 0.5, 77, 0.5 }, new double[] { 11, 1.0, 76, 0.5 },
            new double[] { 11, 1.5, 74, 0.5 }, new double[] { 11, 2.0, 72, 1.5 },
            new double[] { 12, 0.0, 74, 0.5 }, new double[] { 12, 0.5, 77, 0.5 }, new double[] { 12, 1.0, 81, 0.5 },
            new double[] { 12, 1.5, 86, 0.5 }, new double[] { 12, 2.0, 84, 1.0 }, new double[] { 12, 3.0, 81, 0.5 },
            new double[] { 12, 3.5, 77, 0.5 },
            new double[] { 13, 0.0, 79, 0.5 }, new double[] { 13, 0.5, 77, 0.5 }, new double[] { 13, 1.0, 74, 1.0 },
            new double[] { 13, 2.0, 77, 0.5 }, new double[] { 13, 2.5, 79, 0.5 }, new double[] { 13, 3.0, 81, 1.0 },
            new double[] { 14, 0.0, 80, 0.5 }, new double[] { 14, 0.5, 83, 0.5 }, new double[] { 14, 1.0, 88, 1.0 },
            new double[] { 14, 2.0, 86, 0.5 }, new double[] { 14, 2.5, 83, 0.5 }, new double[] { 14, 3.0, 80, 0.5 },
            new double[] { 14, 3.5, 83, 0.5 },
            new double[] { 15, 0.0, 76, 0.25 }, new double[] { 15, 0.25, 80, 0.25 }, new double[] { 15, 0.5, 83, 0.25 },
            new double[] { 15, 0.75, 88, 0.25 }, new double[] { 15, 1.0, 86, 1.0 }, new double[] { 15, 2.0, 83, 0.5 },
            new double[] { 15, 2.5, 80, 0.5 }, new double[] { 15, 3.0, 76, 0.5 }, new double[] { 15, 3.5, 80, 0.5 }
        };
        foreach (double[] m in mel)
        {
            Chip(buf, m[0] * bar + m[1] * beat, (int)m[2], m[3] * beat * 0.85, 0.16);
        }

        float[] wet = LoopReverb(buf, 0.3, 0.8, 0.68);
        RemoveDc(wet);
        Normalize(wet, 0.55);
        return wet;
    }

    // Wall bounce: a soft, rubbery "bup". A short sine that drops in pitch,
    // with a tiny low-passed tap at the front. Quiet and only 70 ms long.
    public static float[] WallBounce()
    {
        var rnd = new Random(4242);
        float[] buf = new float[(int)(0.07 * SR)];
        double ph = 0, lp = 0;
        for (int i = 0; i < buf.Length; i++)
        {
            double t = (double)i / SR;
            double hz = 260 + 520 * Math.Exp(-t / 0.012);              // 780 Hz down to ~260 Hz
            ph += 2 * Math.PI * hz / SR;
            double env = Math.Min(1.0, t / 0.0015) * Math.Exp(-t / 0.018);
            lp += 0.25 * ((rnd.NextDouble() * 2 - 1) - lp);
            double tap = lp * Math.Exp(-t / 0.004);
            buf[i] = (float)(Math.Sin(ph) * env + 0.5 * tap);
        }
        RemoveDc(buf);
        Normalize(buf, 0.6);
        EdgeFade(buf, 0.002);
        return buf;
    }

    // Player hit: a cartoon "bonk". A low thump, a mid noise smack and a
    // wobbly tone that falls, so it reads clearly over the music and is
    // obviously different from the light wall bounce.
    public static float[] PlayerHit()
    {
        var rnd = new Random(777);
        float[] buf = new float[(int)(0.5 * SR)];
        double phThump = 0, phBonk = 0, lp = 0, prev = 0;
        for (int i = 0; i < buf.Length; i++)
        {
            double t = (double)i / SR;
            // Thump: 180 Hz falling to 60 Hz
            double hzT = 60 + 120 * Math.Exp(-t / 0.03);
            phThump += 2 * Math.PI * hzT / SR;
            double thump = Math.Sin(phThump) * Math.Min(1.0, t / 0.002) * Math.Exp(-t / 0.09);
            // Smack: band-passed noise, very short
            double x = rnd.NextDouble() * 2 - 1;
            lp += 0.4 * (x - lp);
            double band = lp - prev * 0.8; prev = lp;
            double smack = band * Math.Exp(-t / 0.015);
            // Bonk: 620 Hz sliding down to 330 Hz with a quick wobble
            double hzB = 330 + 290 * Math.Exp(-t / 0.12);
            hzB *= 1.0 + 0.03 * Math.Sin(2 * Math.PI * 18 * t) * Math.Exp(-t / 0.15);
            phBonk += 2 * Math.PI * hzB / SR;
            double bonk = (Math.Sin(phBonk) + 0.3 * Math.Sin(2 * phBonk))
                        * Math.Min(1.0, t / 0.003) * Math.Exp(-t / 0.14);
            buf[i] = (float)(0.9 * thump + 0.6 * smack + 0.55 * bonk);
        }
        RemoveDc(buf);
        Normalize(buf, 0.8);
        EdgeFade(buf, 0.004);
        return buf;
    }
}
'@

if ($Preview) {
    $files = [ordered]@{
        'snd_music_loop'      = [PcSynth]::RoomTheme()
        'snd_music_toy_catch' = [PcSynth]::ToyTheme()
    }
    foreach ($name in $files.Keys) {
        $path = Join-Path $outDir ($name + '.wav')
        [PcSynth]::WriteWav($path, $files[$name])
        '{0,-20} {1,6:N2} s  {2}' -f $name, ($files[$name].Length / 44100.0), $path
    }
    return
}

# Each sound is only built when it is written, so -Only skips the rest
$makers = [ordered]@{
    'snd_music_loop'        = { [PcSynth]::RoomTheme() }
    'snd_music_toy_catch'   = { [PcSynth]::ToyTheme() }
    'snd_music_toy_dodge'   = { [PcSynth]::DodgeTheme() }
    'snd_feed_crunch'       = { [PcSynth]::Crunch() }
    'snd_pet_chime'         = { [PcSynth]::PetChime() }
    'snd_rest_tone'         = { [PcSynth]::RestTone() }
    'snd_toy_pop'           = { [PcSynth]::Pop() }
    'snd_reward_chime'      = { [PcSynth]::RewardChime() }
    'snd_grow_sting'        = { [PcSynth]::GrowSting() }
    'snd_dodge_wall_bounce' = { [PcSynth]::WallBounce() }
    'snd_dodge_player_hit'  = { [PcSynth]::PlayerHit() }
}
if ($Only) {
    # With -File, "a,b" arrives as one string: split it into names
    $Only = @($Only | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    foreach ($name in $Only) {
        if (-not $makers.Contains($name)) { throw "Unknown sound: $name" }
    }
}
foreach ($name in $makers.Keys) {
    if ($Only -and ($Only -notcontains $name)) { continue }
    $buf = & $makers[$name]
    $path = Join-Path $outDir ($name + '.wav')
    [PcSynth]::WriteWav($path, $buf)
    '{0,-22} {1,6:N2} s  {2}' -f $name, ($buf.Length / 44100.0), $path
}
if ($Only) { return }

# The first room loop, kept only for comparison (not imported into the game)
$archiveDir = Join-Path $outDir 'archive'
New-Item -ItemType Directory -Force -Path $archiveDir | Out-Null
$v1 = [PcSynth]::Music()
[PcSynth]::WriteWav((Join-Path $archiveDir 'snd_music_loop_v1_sleepy.wav'), $v1)
'{0,-20} {1,6:N2} s  {2}' -f 'archive v1 loop', ($v1.Length / 44100.0), (Join-Path $archiveDir 'snd_music_loop_v1_sleepy.wav')
