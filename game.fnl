(local play (require :src.play))

(var pl nil)
(var canvas nil)

(fn smoke? []
  (or (= (os.getenv "BREAK8_SMOKE") "1")
      (let [args (or love.arguments [])]
        (faccumulate [found false i 1 (length args)]
          (or found (= (. args i) "--smoke"))))))

(fn love.load []
  (love.graphics.setDefaultFilter "nearest" "nearest")
  (love.graphics.setLineStyle "rough")
  (love.graphics.setLineJoin "miter")
  (set canvas (love.graphics.newCanvas 1024 1024))
  (canvas:setFilter "nearest" "nearest")
  (set pl (play.new))
  (when (smoke?)
    (local held {:z false :x false :dir 0})
    (for [i 1 240]
      (play.update pl (/ 1 60) held))
    (play.press pl "z")
    (set pl.selected 2)
    (local spin {:z true :x false :dir 0})
    (for [i 1 300]
      (play.update pl (/ 1 60) spin))
    (play.press pl "down")
    (play.press pl "z")
    (play.press pl "x")
    (play.press pl "x")
    (set pl.bboy.state "crash")
    (set pl.bboy.balance 0.0)
    (for [i 1 120]
      (play.update pl (/ 1 60) held))
    (play.go-over pl true)
    (for [i 1 30]
      (play.update pl (/ 1 60) held))
    (play.press pl "z")
    (for [i 1 30]
      (play.update pl (/ 1 60) held))
    (play.press pl "r")
    (print "SMOKE OK")
    (love.event.quit 0)))

(fn love.update [dt]
  (local held {:z (love.keyboard.isDown "z")
               :x (love.keyboard.isDown "x")
               :dir (if (love.keyboard.isDown "left") -1
                        (love.keyboard.isDown "right") 1
                        0)})
  (play.update pl dt held))

(fn love.draw []
  (love.graphics.setCanvas canvas)
  (love.graphics.clear)
  (love.graphics.push)
  (love.graphics.scale 4 4)
  (play.draw pl)
  (love.graphics.pop)
  (love.graphics.setCanvas)
  (love.graphics.setColor 1 1 1 1)
  (love.graphics.draw canvas 0 0))

(fn love.keypressed [key]
  (play.press pl key))
