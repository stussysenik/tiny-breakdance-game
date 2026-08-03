package;

import openfl.events.SampleDataEvent;
import openfl.media.Sound;

class BeatEngine {
    public var bpm: Float = 120.0;
    public var beatInterval: Float;
    public var timeSinceLastBeat: Float = 0.0;
    public var beatCount: Int = 0;

    public var onBeatTrigger: (beatNum: Int) -> Void;

    public function new(bpm: Float = 120.0) {
        this.bpm = bpm;
        this.beatInterval = 60.0 / bpm; // 0.5s for 120 BPM
    }

    public function update(dt: Float): Void {
        timeSinceLastBeat += dt;
        if (timeSinceLastBeat >= beatInterval) {
            timeSinceLastBeat -= beatInterval;
            beatCount++;
            triggerBeat();
        }
    }

    private function triggerBeat(): Void {
        var beatInMeasure = (beatCount - 1) % 4 + 1; // 1, 2, 3, 4
        if (beatInMeasure == 1 || beatInMeasure == 3) {
            playSynthKick();
        } else {
            playSynthSnare();
        }

        if (onBeatTrigger != null) {
            onBeatTrigger(beatCount);
        }
    }

    public function playSynthKick(): Void {
        var sound = new Sound();
        var sampleIndex: Int = 0;
        var sampleRate: Float = 44100.0;
        var duration: Float = 0.15; // 150ms
        var totalSamples: Int = Std.int(sampleRate * duration);

        sound.addEventListener(SampleDataEvent.SAMPLE_DATA, function(event: SampleDataEvent) {
            for (i in 0...2048) {
                if (sampleIndex >= totalSamples) {
                    break;
                }
                var t = sampleIndex / sampleRate;
                // Pitch sweep from 140Hz down to 45Hz
                var freq = 140.0 - (t / duration) * (140.0 - 45.0);
                var vol = 1.0 - (t / duration); // Linear decay
                var val = Math.sin(t * freq * 2.0 * Math.PI) * vol * 0.6;
                event.data.writeFloat(val); // Left channel
                event.data.writeFloat(val); // Right channel
                sampleIndex++;
            }
        });

        try {
            sound.play();
        } catch (e: Dynamic) {
            // Audio context might not be active yet (browser security)
        }
    }

    public function playSynthSnare(): Void {
        var sound = new Sound();
        var sampleIndex: Int = 0;
        var sampleRate: Float = 44100.0;
        var duration: Float = 0.10; // 100ms
        var totalSamples: Int = Std.int(sampleRate * duration);

        sound.addEventListener(SampleDataEvent.SAMPLE_DATA, function(event: SampleDataEvent) {
            for (i in 0...2048) {
                if (sampleIndex >= totalSamples) {
                    break;
                }
                var t = sampleIndex / sampleRate;
                // White noise snare with exponential volume decay
                var noise = Math.random() * 2.0 - 1.0;
                var vol = Math.pow(1.0 - (t / duration), 2.0); // Exponential decay for snare punch
                var val = noise * vol * 0.35;
                event.data.writeFloat(val); // Left
                event.data.writeFloat(val); // Right
                sampleIndex++;
            }
        });

        try {
            sound.play();
        } catch (e: Dynamic) {
            // Audio context might not be active yet
        }
    }

    // Tapping feedback: difference in seconds from nearest beat (-0.25 to +0.25)
    public function getBeatAccuracy(): Float {
        var halfBeat = beatInterval / 2.0;
        if (timeSinceLastBeat < halfBeat) {
            return timeSinceLastBeat; // Late
        } else {
            return timeSinceLastBeat - beatInterval; // Early
        }
    }

    // Get rating of a key tap
    public function rateTap(): String {
        var acc = Math.abs(getBeatAccuracy());
        if (acc <= 0.06) {
            return "PERFECT";
        } else if (acc <= 0.14) {
            return "GOOD";
        } else if (acc <= 0.22) {
            return "OK";
        }
        return "MISS";
    }
}
