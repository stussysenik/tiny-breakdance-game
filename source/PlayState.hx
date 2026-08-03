package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;

class PlayState extends FlxState {
    private var bboy: BboyKinematics;
    private var beat: BeatEngine;
    private var dancer: DancerSprite;

    // UI Panels & Canvas
    private var uiCanvas: FlxSprite;
    private var beatCanvas: FlxSprite;

    // Routine Cards
    private var moves: Array<String> = ["IDLE", "WINDMILL", "FLARE", "HEADSPIN", "FREEZE"];
    private var cardBgs: Array<FlxSprite> = [];
    private var cardTexts: Array<FlxText> = [];
    private var selectedIndex: Int = 0;

    // Debugger Text Readouts
    private var txtState: FlxText;
    private var txtSpeed: FlxText;
    private var txtBalance: FlxText;
    private var txtStability: FlxText;

    // Status / Rhythm Text Readouts
    private var txtScore: FlxText;
    private var txtRating: FlxText;
    private var txtCombo: FlxText;

    // Gameplay State variables
    private var score: Int = 0;
    private var combo: Int = 0;
    private var notes: Array<Float> = [];
    private var noteSpeed: Float = 300.0; // Pixels per second
    private var ratingTimer: Float = 0.0;

    override public function create(): Void {
        super.create();

        // 1. Initialize Runtimes
        bboy = new BboyKinematics();
        
        // Setup Beat Engine at 120 BPM
        beat = new BeatEngine(120.0);
        beat.onBeatTrigger = onBeat;

        // 2. Draw static UI layout panels onto uiCanvas
        uiCanvas = new FlxSprite(0, 0);
        uiCanvas.makeGraphic(256, 256, ColorPalette.BACKGROUND, true);
        
        var borderStyle = { thickness: 1.0, color: ColorPalette.CHARCOAL };
        
        // Viewport Frame
        FlxSpriteUtil.drawRect(uiCanvas, 6, 6, 148, 138, ColorPalette.BACKGROUND, borderStyle);
        // Viewport Canvas Area
        FlxSpriteUtil.drawRect(uiCanvas, 12, 18, 136, 120, ColorPalette.CARD_SURFACE, borderStyle);
        
        // Debugger Frame
        FlxSpriteUtil.drawRect(uiCanvas, 6, 148, 148, 74, ColorPalette.BACKGROUND, borderStyle);

        // Editor Frame
        FlxSpriteUtil.drawRect(uiCanvas, 158, 6, 92, 216, ColorPalette.BACKGROUND, borderStyle);

        // Rhythm Bar Frame
        FlxSpriteUtil.drawRect(uiCanvas, 6, 226, 244, 24, ColorPalette.BACKGROUND, borderStyle);
        
        add(uiCanvas);

        // 3. Setup Texts for Titles
        var titleStyle = { size: 7, color: ColorPalette.CHARCOAL };
        
        var tConsole = new FlxText(10, 8, 140, "BREAK-8 CONSOLE", 7);
        tConsole.color = ColorPalette.CHARCOAL;
        add(tConsole);

        var tDebug = new FlxText(10, 150, 140, "KINEMATICS DEBUG", 7);
        tDebug.color = ColorPalette.CHARCOAL;
        add(tDebug);

        var tEditor = new FlxText(162, 8, 80, "ROUTINE DECK", 7);
        tEditor.color = ColorPalette.CHARCOAL;
        add(tEditor);

        // 4. Setup Debugger Value Readouts
        var labelStyle = { size: 6, color: ColorPalette.TEXT_MUTED };
        var valStyle = { size: 7, color: ColorPalette.CHARCOAL };

        var lState = new FlxText(12, 162, 60, "STATE", 6);
        lState.color = ColorPalette.TEXT_MUTED;
        add(lState);
        txtState = new FlxText(70, 161, 78, "Idle", 7);
        txtState.color = ColorPalette.CHARCOAL;
        add(txtState);

        var lSpeed = new FlxText(12, 175, 60, "VELOCITY", 6);
        lSpeed.color = ColorPalette.TEXT_MUTED;
        add(lSpeed);
        txtSpeed = new FlxText(70, 174, 78, "0°/s", 7);
        txtSpeed.color = ColorPalette.CHARCOAL;
        add(txtSpeed);

        var lBalance = new FlxText(12, 188, 60, "BALANCE", 6);
        lBalance.color = ColorPalette.TEXT_MUTED;
        add(lBalance);
        txtBalance = new FlxText(70, 187, 78, "100%", 7);
        txtBalance.color = ColorPalette.CHARCOAL;
        add(txtBalance);

        var lStability = new FlxText(12, 201, 60, "STABILITY", 6);
        lStability.color = ColorPalette.TEXT_MUTED;
        add(lStability);
        txtStability = new FlxText(70, 200, 78, "STABLE", 7);
        txtStability.color = ColorPalette.CHARCOAL;
        add(txtStability);

        // 5. Setup Routine Cards UI
        for (i in 0...moves.length) {
            var cy = 20 + i * 22;
            var cardBg = new FlxSprite(162, cy);
            cardBg.makeGraphic(84, 18, ColorPalette.CARD_SURFACE, true);
            
            // Thin outline around cards
            FlxSpriteUtil.drawRect(cardBg, 0, 0, 84, 18, FlxColor.TRANSPARENT, { thickness: 1.0, color: ColorPalette.CHARCOAL });
            add(cardBg);
            cardBgs.push(cardBg);

            var cardTxt = new FlxText(166, cy + 3, 76, moves[i], 8);
            cardTxt.color = ColorPalette.CHARCOAL;
            add(cardTxt);
            cardTexts.push(cardTxt);
        }
        updateCards();

        // 6. Setup Rhythmic Beat canvas (scrolling notes)
        beatCanvas = new FlxSprite(6, 226);
        beatCanvas.makeGraphic(244, 24, FlxColor.TRANSPARENT, true);
        add(beatCanvas);

        // Rhythm Bar readouts
        txtRating = new FlxText(12, 214, 80, "READY", 8);
        txtRating.color = ColorPalette.COBALT_BLUE;
        add(txtRating);

        txtScore = new FlxText(158, 214, 90, "SCORE: 0", 8);
        txtScore.color = ColorPalette.CHARCOAL;
        add(txtScore);

        txtCombo = new FlxText(95, 214, 60, "x0", 8);
        txtCombo.color = ColorPalette.TERRACOTTA;
        add(txtCombo);

        // 7. Add Procedural Dancer
        dancer = new DancerSprite(bboy);
        add(dancer);
        
        // Adjust note speed to align with BPM timing (beat takes 0.6s to scroll 180px)
        noteSpeed = 180.0 / beat.beatInterval;
    }

    override public function update(elapsed: Float): Void {
        super.update(elapsed);

        // 1. Process Timers
        if (ratingTimer > 0.0) {
            ratingTimer -= elapsed;
            if (ratingTimer <= 0.0) {
                txtRating.color = ColorPalette.COBALT_BLUE;
                txtRating.text = bboy.state == "crash" ? "CRASHED" : "READY";
            }
        }

        // 2. Input Handling
        var zPressed = FlxG.keys.pressed.Z;
        var xPressed = FlxG.keys.pressed.X;
        var balanceDir = 0;
        if (FlxG.keys.pressed.LEFT) {
            balanceDir = -1;
        } else if (FlxG.keys.pressed.RIGHT) {
            balanceDir = 1;
        }

        // Quick restart button
        if (FlxG.keys.justPressed.R) {
            resetGame();
            return;
        }

        // Target Move Selection (Up / Down arrows)
        var oldIndex = selectedIndex;
        if (FlxG.keys.justPressed.UP) {
            selectedIndex = (selectedIndex - 1 + moves.length) % moves.length;
        } else if (FlxG.keys.justPressed.DOWN) {
            selectedIndex = (selectedIndex + 1) % moves.length;
        }
        
        if (selectedIndex != oldIndex) {
            updateCards();
            // Try to hit timing on transition
            assessTimingInput();
        }

        // Rate rhythmic action buttons Z and X
        if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.X) {
            assessTimingInput();
        }

        // 3. Update Physics & Kinematics
        var targetMove = moves[selectedIndex].toLowerCase();
        bboy.update(elapsed, targetMove, zPressed, xPressed, balanceDir);

        // 4. Update Beat Tracker clock and scroll notes
        beat.update(elapsed);
        updateNotes(elapsed);

        // 5. Update Debugger Readouts
        txtState.text = bboy.state.toUpperCase();
        txtSpeed.text = Std.int(bboy.velocity) + "°/s";
        txtBalance.text = Std.int(bboy.balance) + "%";

        // Stability indicator based on balance values
        if (bboy.state == "crash") {
            txtStability.text = "DESTROYED";
            txtStability.color = ColorPalette.TERRACOTTA;
        } else if (bboy.balance > 75) {
            txtStability.text = "PERFECT";
            txtStability.color = ColorPalette.CHARCOAL;
        } else if (bboy.balance > 40) {
            txtStability.text = "STABLE";
            txtStability.color = ColorPalette.CHARCOAL;
        } else {
            txtStability.text = "FALLING!";
            txtStability.color = ColorPalette.TERRACOTTA;
        }
    }

    private function updateCards(): Void {
        for (i in 0...moves.length) {
            var bg = cardBgs[i];
            var txt = cardTexts[i];
            
            // Clean graphic background first
            bg.makeGraphic(84, 18, ColorPalette.CARD_SURFACE, true);
            
            if (i == selectedIndex) {
                // Highlight active card
                bg.makeGraphic(84, 18, ColorPalette.CARD_ACTIVE, true);
                txt.color = ColorPalette.CHARCOAL;
            } else {
                txt.color = ColorPalette.TEXT_MUTED;
            }
            
            // Re-draw border outline
            FlxSpriteUtil.drawRect(bg, 0, 0, 84, 18, FlxColor.TRANSPARENT, { thickness: 1.0, color: ColorPalette.CHARCOAL });
        }
    }

    private function onBeat(beatCount: Int): Void {
        // Spawn a new note at x = 220 (right side of scrolling tracker)
        if (bboy.state != "crash") {
            notes.push(220.0);
        }
    }

    private function updateNotes(elapsed: Float): Void {
        // Clear beatCanvas each frame
        FlxSpriteUtil.fill(beatCanvas, FlxColor.TRANSPARENT);

        // Draw static target beat circle (threshold at x = 40)
        FlxSpriteUtil.drawCircle(beatCanvas, 40, 12, 4.0, ColorPalette.COBALT_BLUE, { thickness: 1.0, color: ColorPalette.CHARCOAL });
        
        // Small alignment indicator ticks
        FlxSpriteUtil.drawLine(beatCanvas, 40, 3, 40, 7, { thickness: 1.0, color: ColorPalette.CHARCOAL });
        FlxSpriteUtil.drawLine(beatCanvas, 40, 17, 40, 21, { thickness: 1.0, color: ColorPalette.CHARCOAL });

        // Update and draw scrolling note markers
        var index = notes.length - 1;
        while (index >= 0) {
            notes[index] -= noteSpeed * elapsed;
            
            var noteX = notes[index];
            if (noteX < 10.0) {
                // Miss if the note scrolls completely off-screen left
                notes.splice(index, 1);
                triggerMiss();
            } else {
                // Draw note node
                FlxSpriteUtil.drawRect(beatCanvas, noteX - 2.0, 7.0, 4.0, 10.0, ColorPalette.TERRACOTTA, { thickness: 1.0, color: ColorPalette.CHARCOAL });
            }
            index--;
        }
    }

    private function assessTimingInput(): Void {
        if (bboy.state == "crash") return;

        var rating = beat.rateTap();
        
        if (rating == "PERFECT" || rating == "GOOD" || rating == "OK") {
            // Find and consume the nearest note
            var nearestIndex = -1;
            var minDistance = 999.0;
            
            for (i in 0...notes.length) {
                var dist = Math.abs(notes[i] - 40.0);
                if (dist < minDistance) {
                    minDistance = dist;
                    nearestIndex = i;
                }
            }
            
            if (nearestIndex != -1 && minDistance < 25.0) {
                // Remove note
                notes.splice(nearestIndex, 1);
                
                // Add points
                var pts = rating == "PERFECT" ? 100 : (rating == "GOOD" ? 50 : 20);
                combo++;
                score += pts * combo;
                
                txtRating.text = rating;
                txtRating.color = rating == "PERFECT" ? ColorPalette.CARD_ACTIVE : ColorPalette.COBALT_BLUE;
                ratingTimer = 0.5;
                
                txtScore.text = "SCORE: " + score;
                txtCombo.text = "x" + combo;
                
                // Successful timing rewards balance stability
                bboy.balance = Math.min(100.0, bboy.balance + 10.0);
            }
        }
    }

    private function triggerMiss(): Void {
        if (bboy.state == "crash") return;

        combo = 0;
        txtRating.text = "MISS";
        txtRating.color = ColorPalette.TERRACOTTA;
        ratingTimer = 0.5;
        txtCombo.text = "x0";
        
        // Misses penalise balance
        bboy.balance = Math.max(0.0, bboy.balance - 8.0);
        if (bboy.balance <= 0.0) {
            bboy.state = "crash";
            bboy.velocity = 0;
            txtRating.text = "CRASHED";
            txtRating.color = ColorPalette.TERRACOTTA;
        }
    }

    private function resetGame(): Void {
        score = 0;
        combo = 0;
        notes = [];
        bboy.reset();
        selectedIndex = 0;
        updateCards();
        txtScore.text = "SCORE: 0";
        txtRating.text = "READY";
        txtRating.color = ColorPalette.COBALT_BLUE;
        txtCombo.text = "x0";
    }
}
