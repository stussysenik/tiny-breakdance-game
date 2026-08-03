package;

import flixel.FlxGame;
import openfl.display.Sprite;

class Main extends Sprite {
    public function new() {
        super();
        // 256x256 logical canvas, starts PlayState, 60 FPS update/draw rate, skips start intro splash.
        addChild(new FlxGame(256, 256, PlayState, 60, 60, true, true));
	}
}
