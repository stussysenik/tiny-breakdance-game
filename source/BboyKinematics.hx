package;

class Joint {
    public var x: Float;
    public var y: Float;
    public var name: String;

    public function new(name: String, x: Float, y: Float) {
        this.name = name;
        this.x = x;
        this.y = y;
    }
}

class BboyKinematics {
    public var hips: Joint;
    public var neck: Joint;
    public var head: Joint;
    public var lShoulder: Joint;
    public var lElbow: Joint;
    public var lHand: Joint;
    public var rShoulder: Joint;
    public var rElbow: Joint;
    public var rHand: Joint;
    public var lHip: Joint;
    public var lKnee: Joint;
    public var lFoot: Joint;
    public var rHip: Joint;
    public var rKnee: Joint;
    public var rFoot: Joint;

    public var state: String = "idle"; // "idle", "windmill", "flare", "headspin", "freeze", "crash"
    public var velocity: Float = 0.0;    // degrees per second
    public var torsoAngle: Float = -90.0; // degrees (-90 = straight up)
    public var balance: Float = 100.0;   // 0 to 100
    public var phase: Float = 0.0;       // time oscillator

    // Segment lengths
    private static inline var L_TORSO: Float = 16.0;
    private static inline var L_HEAD: Float = 6.0;
    private static inline var L_LIMB: Float = 10.0;

    public function new() {
        hips = new Joint("hips", 77.0, 70.0);
        neck = new Joint("neck", 77.0, 70.0 - L_TORSO);
        head = new Joint("head", 77.0, 70.0 - L_TORSO - L_HEAD);

        lShoulder = new Joint("lShoulder", 0, 0);
        lElbow = new Joint("lElbow", 0, 0);
        lHand = new Joint("lHand", 0, 0);

        rShoulder = new Joint("rShoulder", 0, 0);
        rElbow = new Joint("rElbow", 0, 0);
        rHand = new Joint("rHand", 0, 0);

        lHip = new Joint("lHip", 0, 0);
        lKnee = new Joint("lKnee", 0, 0);
        lFoot = new Joint("lFoot", 0, 0);

        rHip = new Joint("rHip", 0, 0);
        rKnee = new Joint("rKnee", 0, 0);
        rFoot = new Joint("rFoot", 0, 0);

        updateJoints();
    }

    public function reset(): Void {
        state = "idle";
        velocity = 0.0;
        torsoAngle = -90.0;
        balance = 100.0;
        phase = 0.0;
        hips.x = 77.0;
        hips.y = 70.0;
        updateJoints();
    }

    public function update(dt: Float, targetState: String, zPressed: Bool, xPressed: Bool, balanceDir: Int): Void {
        phase += dt;

        // Transition handling (if not crashed)
        if (state != "crash") {
            if (xPressed && state != "freeze") {
                state = "freeze";
                velocity *= 0.3; // slow down for freeze
            } else if (!xPressed && state == "freeze") {
                state = "idle";
            } else if (state != "freeze" && state != targetState) {
                state = targetState;
            }
        }

        // State Machine Physics
        switch (state) {
            case "idle":
                // Idle standing/breathing
                hips.x = 77.0;
                hips.y = 75.0 + Math.sin(phase * 4.0) * 1.5;
                torsoAngle = -90.0 + Math.sin(phase * 2.0) * 2.0;
                velocity = 0.0;
                balance = Math.min(100.0, balance + dt * 40.0); // recover balance

            case "windmill":
                // Spin torque and friction
                if (zPressed) {
                    velocity += 350.0 * dt;
                } else {
                    velocity -= 80.0 * dt;
                }
                
                // Rotational limits
                if (velocity > 600.0) velocity = 600.0;
                if (velocity < 80.0) velocity = 80.0; // keep spinning slightly

                torsoAngle += velocity * dt;

                // Windmill motion: Hips stay low, roll left/right
                hips.x = 77.0 + Math.sin(torsoAngle * Math.PI / 180.0) * 10.0;
                hips.y = 88.0 + Math.abs(Math.cos(torsoAngle * Math.PI / 180.0)) * 6.0;

                // Balance management
                var idealCorrection = -Math.sin(torsoAngle * Math.PI / 180.0);
                if (balanceDir != 0) {
                    // Correct balance with arrows
                    balance += dt * 30.0;
                } else {
                    // Lose balance naturally during spin
                    balance -= dt * (Math.abs(idealCorrection) * 15.0);
                }
                
                if (balance > 100.0) balance = 100.0;
                if (balance < 0.0) {
                    balance = 0.0;
                    state = "crash";
                    velocity = 0.0;
                }

            case "flare":
                // Flares are continuous circular swings
                if (zPressed) {
                    velocity += 280.0 * dt;
                } else {
                    velocity -= 60.0 * dt;
                }
                if (velocity > 450.0) velocity = 450.0;
                if (velocity < 100.0) velocity = 100.0;

                torsoAngle += velocity * dt;

                // Circular motion of hips
                var rad = torsoAngle * Math.PI / 180.0;
                hips.x = 77.0 + Math.cos(rad) * 16.0;
                hips.y = 76.0 + Math.sin(rad) * 8.0;

                // Balance loss if off tempo
                balance -= dt * 10.0;
                if (balanceDir != 0) {
                    balance = Math.min(100.0, balance + dt * 25.0);
                }
                
                if (balance < 0.0) {
                    balance = 0.0;
                    state = "crash";
                    velocity = 0.0;
                }

            case "headspin":
                // Vertical spinning on the head
                if (zPressed) {
                    velocity += 400.0 * dt;
                } else {
                    velocity -= 100.0 * dt;
                }
                if (velocity > 800.0) velocity = 800.0;
                if (velocity < 150.0) velocity = 150.0;

                torsoAngle += velocity * dt;

                // Head is on the ground
                hips.x = 77.0 + Math.sin(phase * 10.0) * (1.0 - balance / 100.0) * 8.0;
                hips.y = 66.0; // hips suspended above head

                // Balance decays rapidly unless actively corrected
                balance -= dt * 25.0;
                if (balanceDir != 0) {
                    balance = Math.min(100.0, balance + dt * 45.0);
                }

                if (balance < 0.0) {
                    balance = 0.0;
                    state = "crash";
                    velocity = 0.0;
                }

            case "freeze":
                // Locking body position
                velocity = Math.max(0, velocity - 400.0 * dt);
                
                // Tilt body in freeze stab
                hips.x = 77.0;
                hips.y = 80.0;
                torsoAngle = -135.0; // lean into stab

                // Require holding correct balance key
                if (balanceDir == 0) {
                    balance -= dt * 50.0;
                } else {
                    balance = Math.min(100.0, balance + dt * 40.0);
                }

                if (balance < 0.0) {
                    balance = 0.0;
                    state = "crash";
                    velocity = 0.0;
                }

            case "crash":
                // Falling onto cardboard
                hips.y = Math.min(95.0, hips.y + dt * 120.0); // fall to floor
                torsoAngle = torsoAngle * 0.95 + 10.0 * 0.05; // flatten out
                velocity = 0.0;
                balance = 0.0;
        }

        updateJoints();
    }

    private function updateJoints(): Void {
        var rad = torsoAngle * Math.PI / 180.0;
        
        // Torso segment (Hips -> Neck)
        neck.x = hips.x + Math.cos(rad) * L_TORSO;
        neck.y = hips.y + Math.sin(rad) * L_TORSO;

        // Head segment (Neck -> Head)
        head.x = neck.x + Math.cos(rad) * L_HEAD;
        head.y = neck.y + Math.sin(rad) * L_HEAD;

        // Shoulders offset from Neck
        var shoulderOffsetAngle = rad + Math.PI / 2.0;
        lShoulder.x = neck.x + Math.cos(shoulderOffsetAngle) * 4.0;
        lShoulder.y = neck.y + Math.sin(shoulderOffsetAngle) * 4.0;
        rShoulder.x = neck.x - Math.cos(shoulderOffsetAngle) * 4.0;
        rShoulder.y = neck.y - Math.sin(shoulderOffsetAngle) * 4.0;

        // Hip offsets
        var hipOffsetAngle = rad + Math.PI / 2.0;
        lHip.x = hips.x + Math.cos(hipOffsetAngle) * 3.0;
        lHip.y = hips.y + Math.sin(hipOffsetAngle) * 3.0;
        rHip.x = hips.x - Math.cos(hipOffsetAngle) * 3.0;
        rHip.y = hips.y - Math.sin(hipOffsetAngle) * 3.0;

        // Positional math based on states
        if (state == "idle") {
            // Left arm relaxed down
            lElbow.x = lShoulder.x + 3.0;
            lElbow.y = lShoulder.y + 6.0;
            lHand.x = lElbow.x + 1.0;
            lHand.y = lElbow.y + 5.0;

            // Right arm relaxed down
            rElbow.x = rShoulder.x - 3.0;
            rElbow.y = rShoulder.y + 6.0;
            rHand.x = rElbow.x - 1.0;
            rHand.y = rElbow.y + 5.0;

            // Legs standing on ground
            lKnee.x = lHip.x + 1.0;
            lKnee.y = lHip.y + 8.0;
            lFoot.x = lKnee.x;
            lFoot.y = 95.0; // Floor level

            rKnee.x = rHip.x - 1.0;
            rKnee.y = rHip.y + 8.0;
            rFoot.x = rKnee.x;
            rFoot.y = 95.0; // Floor level
        }
        else if (state == "windmill") {
            // Legs spread in a wide V
            var legLRad = rad + Math.PI - 0.7;
            var legRRad = rad + Math.PI + 0.7;

            lKnee.x = lHip.x + Math.cos(legLRad) * (L_LIMB * 0.8);
            lKnee.y = lHip.y + Math.sin(legLRad) * (L_LIMB * 0.8);
            lFoot.x = lKnee.x + Math.cos(legLRad) * (L_LIMB * 0.8);
            lFoot.y = lKnee.y + Math.sin(legLRad) * (L_LIMB * 0.8);

            rKnee.x = rHip.x + Math.cos(legRRad) * (L_LIMB * 0.8);
            rKnee.y = rHip.y + Math.sin(legRRad) * (L_LIMB * 0.8);
            rFoot.x = rKnee.x + Math.cos(legRRad) * (L_LIMB * 0.8);
            rFoot.y = rKnee.y + Math.sin(legRRad) * (L_LIMB * 0.8);

            // Arms tucked for rolling
            lElbow.x = lShoulder.x + Math.cos(rad - 0.5) * 5.0;
            lElbow.y = lShoulder.y + Math.sin(rad - 0.5) * 5.0;
            lHand.x = lElbow.x + Math.cos(rad + 0.5) * 4.0;
            lHand.y = lElbow.y + Math.sin(rad + 0.5) * 4.0;

            rElbow.x = rShoulder.x + Math.cos(rad + 0.5) * 5.0;
            rElbow.y = rShoulder.y + Math.sin(rad + 0.5) * 5.0;
            rHand.x = rElbow.x + Math.cos(rad - 0.5) * 4.0;
            rHand.y = rElbow.y + Math.sin(rad - 0.5) * 4.0;
        }
        else if (state == "flare") {
            // Legs swing dynamically in phase
            var legPhase = phase * 5.0;
            var legLRad = rad + Math.PI + Math.sin(legPhase) * 0.8;
            var legRRad = rad + Math.PI + Math.cos(legPhase) * 0.8;

            lKnee.x = lHip.x + Math.cos(legLRad) * L_LIMB;
            lKnee.y = lHip.y + Math.sin(legLRad) * L_LIMB;
            lFoot.x = lKnee.x + Math.cos(legLRad + 0.3) * L_LIMB;
            lFoot.y = lKnee.y + Math.sin(legLRad + 0.3) * L_LIMB;

            rKnee.x = rHip.x + Math.cos(legRRad) * L_LIMB;
            rKnee.y = rHip.y + Math.sin(legRRad) * L_LIMB;
            rFoot.x = rKnee.x + Math.cos(legRRad - 0.3) * L_LIMB;
            rFoot.y = rKnee.y + Math.sin(legRRad - 0.3) * L_LIMB;

            // Hands alternating planting on floor (y=95)
            var swingCos = Math.cos(legPhase);
            if (swingCos > 0) {
                // Left hand down
                lHand.x = lShoulder.x - 3.0;
                lHand.y = 95.0;
                lElbow.x = (lShoulder.x + lHand.x) / 2.0 - 2.0;
                lElbow.y = (lShoulder.y + lHand.y) / 2.0;

                // Right hand up
                rElbow.x = rShoulder.x + 3.0;
                rElbow.y = rShoulder.y - 3.0;
                rHand.x = rElbow.x + 3.0;
                rHand.y = rElbow.y - 2.0;
            } else {
                // Right hand down
                rHand.x = rShoulder.x + 3.0;
                rHand.y = 95.0;
                rElbow.x = (rShoulder.x + rHand.x) / 2.0 + 2.0;
                rElbow.y = (rShoulder.y + rHand.y) / 2.0;

                // Left hand up
                lElbow.x = lShoulder.x - 3.0;
                lElbow.y = lShoulder.y - 3.0;
                lHand.x = lElbow.x - 3.0;
                lHand.y = lElbow.y - 2.0;
            }
        }
        else if (state == "headspin") {
            // Head is locked at floor level
            head.x = 77.0;
            head.y = 95.0;
            neck.x = head.x - Math.cos(rad) * L_HEAD;
            neck.y = head.y - Math.sin(rad) * L_HEAD;
            hips.x = neck.x - Math.cos(rad) * L_TORSO;
            hips.y = neck.y - Math.sin(rad) * L_TORSO;

            // Hip offsets
            lHip.x = hips.x + Math.cos(rad + Math.PI / 2.0) * 3.0;
            lHip.y = hips.y + Math.sin(rad + Math.PI / 2.0) * 3.0;
            rHip.x = hips.x - Math.cos(rad + Math.PI / 2.0) * 3.0;
            rHip.y = hips.y - Math.sin(rad + Math.PI / 2.0) * 3.0;

            // Legs wide V in air
            var legLRad = rad - 0.6;
            var legRRad = rad + 0.6;

            lKnee.x = lHip.x + Math.cos(legLRad) * L_LIMB;
            lKnee.y = lHip.y + Math.sin(legLRad) * L_LIMB;
            lFoot.x = lKnee.x + Math.cos(legLRad) * L_LIMB;
            lFoot.y = lKnee.y + Math.sin(legLRad) * L_LIMB;

            rKnee.x = rHip.x + Math.cos(legRRad) * L_LIMB;
            rKnee.y = rHip.y + Math.sin(legRRad) * L_LIMB;
            rFoot.x = rKnee.x + Math.cos(legRRad) * L_LIMB;
            rFoot.y = rKnee.y + Math.sin(legRRad) * L_LIMB;

            // Arms balance in air
            lElbow.x = lShoulder.x + Math.cos(rad + 1.2) * 6.0;
            lElbow.y = lShoulder.y + Math.sin(rad + 1.2) * 6.0;
            lHand.x = lElbow.x + Math.cos(rad + 0.6) * 5.0;
            lHand.y = lElbow.y + Math.sin(rad + 0.6) * 5.0;

            rElbow.x = rShoulder.x + Math.cos(rad - 1.2) * 6.0;
            rElbow.y = rShoulder.y + Math.sin(rad - 1.2) * 6.0;
            rHand.x = rElbow.x + Math.cos(rad - 0.6) * 5.0;
            rHand.y = rElbow.y + Math.sin(rad - 0.6) * 5.0;
        }
        else if (state == "freeze") {
            // Left hand supporting body at y=95
            lHand.x = 77.0 - 8.0;
            lHand.y = 95.0;
            lElbow.x = lHand.x - 3.0;
            lElbow.y = (lShoulder.y + lHand.y) / 2.0;

            // Right arm styled freeze (holding hip or high)
            rElbow.x = rShoulder.x + 4.0;
            rElbow.y = rShoulder.y - 6.0;
            rHand.x = rElbow.x + 3.0;
            rHand.y = rElbow.y + 4.0;

            // Legs tucked stylishly
            var legLRad = rad + Math.PI - 0.4;
            var legRRad = rad + Math.PI + 0.8;

            lKnee.x = lHip.x + Math.cos(legLRad) * 8.0;
            lKnee.y = lHip.y + Math.sin(legLRad) * 8.0;
            lFoot.x = lKnee.x + Math.cos(legLRad + 1.2) * 6.0;
            lFoot.y = lKnee.y + Math.sin(legLRad + 1.2) * 6.0;

            rKnee.x = rHip.x + Math.cos(legRRad) * 8.0;
            rKnee.y = rHip.y + Math.sin(legRRad) * 8.0;
            rFoot.x = rKnee.x + Math.cos(legRRad - 1.0) * 6.0;
            rFoot.y = rKnee.y + Math.sin(legRRad - 1.0) * 6.0;
        }
        else if (state == "crash") {
            // Limp joints scattered on floor
            lHand.x = lShoulder.x - 5.0; lHand.y = 95.0;
            rHand.x = rShoulder.x + 5.0; rHand.y = 95.0;
            lElbow.x = (lShoulder.x + lHand.x)/2.0; lElbow.y = 92.0;
            rElbow.x = (rShoulder.x + rHand.x)/2.0; rElbow.y = 92.0;

            lFoot.x = lHip.x - 8.0; lFoot.y = 95.0;
            rFoot.x = rHip.x + 8.0; rFoot.y = 95.0;
            lKnee.x = (lHip.x + lFoot.x)/2.0; lKnee.y = 94.0;
            rKnee.x = (rHip.x + rFoot.x)/2.0; rKnee.y = 94.0;
            head.y = 94.0;
        }
    }
}
