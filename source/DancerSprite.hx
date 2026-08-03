package;

import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;

class DancerSprite extends FlxSprite {
    private var bboy: BboyKinematics;

    public function new(bboy: BboyKinematics) {
        super(0, 0);
        this.bboy = bboy;
        
        // Setup drawing canvas size of 256x256 to overlay perfectly
        makeGraphic(256, 256, FlxColor.TRANSPARENT, true);
    }

    override public function update(elapsed: Float): Void {
        super.update(elapsed);
        
        // Clear canvas
        FlxSpriteUtil.fill(this, FlxColor.TRANSPARENT);
        
        // Draw spotlight beams
        drawSpotlight();

        // Draw cardboard
        drawCardboard();

        // Line styles
        var thickStyle = { thickness: 2.0, color: ColorPalette.CHARCOAL };
        var thinStyle = { thickness: 1.0, color: ColorPalette.CHARCOAL };

        // 1. Torso (Hips to Neck)
        FlxSpriteUtil.drawLine(this, bboy.hips.x, bboy.hips.y, bboy.neck.x, bboy.neck.y, thickStyle);

        // 2. Head (Circle)
        FlxSpriteUtil.drawCircle(this, bboy.head.x, bboy.head.y, 3.5, ColorPalette.CHARCOAL);

        // 3. Left Arm
        FlxSpriteUtil.drawLine(this, bboy.lShoulder.x, bboy.lShoulder.y, bboy.lElbow.x, bboy.lElbow.y, thinStyle);
        FlxSpriteUtil.drawLine(this, bboy.lElbow.x, bboy.lElbow.y, bboy.lHand.x, bboy.lHand.y, thinStyle);

        // 4. Right Arm
        FlxSpriteUtil.drawLine(this, bboy.rShoulder.x, bboy.rShoulder.y, bboy.rElbow.x, bboy.rElbow.y, thinStyle);
        FlxSpriteUtil.drawLine(this, bboy.rElbow.x, bboy.rElbow.y, bboy.rHand.x, bboy.rHand.y, thinStyle);

        // 5. Left Leg
        FlxSpriteUtil.drawLine(this, bboy.lHip.x, bboy.lHip.y, bboy.lKnee.x, bboy.lKnee.y, thickStyle);
        FlxSpriteUtil.drawLine(this, bboy.lKnee.x, bboy.lKnee.y, bboy.lFoot.x, bboy.lFoot.y, thickStyle);

        // 6. Right Leg
        FlxSpriteUtil.drawLine(this, bboy.rHip.x, bboy.rHip.y, bboy.rKnee.x, bboy.rKnee.y, thickStyle);
        FlxSpriteUtil.drawLine(this, bboy.rKnee.x, bboy.rKnee.y, bboy.rFoot.x, bboy.rFoot.y, thickStyle);

        // Draw small joint nodes for hands and feet
        FlxSpriteUtil.drawCircle(this, bboy.lHand.x, bboy.lHand.y, 1.2, ColorPalette.CHARCOAL);
        FlxSpriteUtil.drawCircle(this, bboy.rHand.x, bboy.rHand.y, 1.2, ColorPalette.CHARCOAL);
        FlxSpriteUtil.drawCircle(this, bboy.lFoot.x, bboy.lFoot.y, 1.5, ColorPalette.CHARCOAL);
        FlxSpriteUtil.drawCircle(this, bboy.rFoot.x, bboy.rFoot.y, 1.5, ColorPalette.CHARCOAL);
    }

    private function drawSpotlight(): Void {
        // Subtle background light beams
        var beamStyle = { thickness: 1.0, color: 0xFFE2DEC9 };
        FlxSpriteUtil.drawLine(this, 13, 20, 77, 75, beamStyle);
        FlxSpriteUtil.drawLine(this, 141, 20, 77, 75, beamStyle);
    }

    private function drawCardboard(): Void {
        // B-boy cardboard floor
        FlxSpriteUtil.drawRect(this, 28, 95, 98, 7, ColorPalette.CARD_SURFACE, { thickness: 1.0, color: ColorPalette.CHARCOAL });
    }
}
