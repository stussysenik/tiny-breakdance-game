(local {:abs abs :min min :max max} math)
(local pal (require :src.palette))
(local kin (require :src.kin))
(local beat (require :src.beat))
(local body (require :src.body))

(local moves ["IDLE" "WINDMILL" "FLARE" "HEADSPIN" "FREEZE"])
(local POWERS ["windmill" "flare" "headspin"])
(local TARGET-X 40.0)
(local SPAWN-X 220.0)
(local NOTE-DIST 180.0)

(fn col [c] (love.graphics.setColor (unpack c)))
(fn txt [str x y] (love.graphics.print str x y))

(fn panel [x y w h fill]
  (col fill)
  (love.graphics.rectangle "fill" x y w h)
  (col pal.ink)
  (love.graphics.setLineWidth 1.0)
  (love.graphics.rectangle "line" x y w h))

(fn in? [needle hay]
  (accumulate [found false _ m (ipairs hay)] (or found (= m needle))))

(fn new []
  (let [pl {:bboy (kin.new)
            :selected 1
            :score 0
            :combo 0
            :perfect-streak 0
            :flow 0.0
            :punch 0.0
            :trail []
            :puffs []
            :last-state "idle"
            :notes []
            :note-speed 0.0
            :rating "READY"
            :rating-color pal.cobalt
            :rating-timer 0.0
            :f8 (love.graphics.newFont 8)
            :f7 (love.graphics.newFont 7)
            :f6 (love.graphics.newFont 6)}
        be (beat.new 120.0)]
    (set pl.beat be)
    (set be.on-beat (fn [_] (when (not= pl.bboy.state "crash")
                              (table.insert pl.notes SPAWN-X)
                              (when (and (> pl.combo 0) (= (% pl.combo 10) 0))
                                (beat.play-roar be)
                                (table.insert pl.notes SPAWN-X)))))
    (set pl.note-speed (/ NOTE-DIST be.interval))
    pl))

(fn stability [b]
  (if (= b.state "crash") (values "DESTROYED" pal.terra)
      (> b.balance 75) (values "PERFECT" pal.ink)
      (> b.balance 40) (values "STABLE" pal.ink)
      (values "FALLING!" pal.terra)))

(fn assess [pl]
  (when (not= pl.bboy.state "crash")
    (let [rating (beat.rate-tap pl.beat)]
      (when (or (= rating "PERFECT") (= rating "GOOD") (= rating "OK"))
        (var (nearest min-dist) (values -1 999.0))
        (each [i x (ipairs pl.notes)]
          (let [d (abs (- x TARGET-X))]
            (when (< d min-dist)
              (set min-dist d)
              (set nearest i))))
        (when (and (not= nearest -1) (< min-dist 25.0))
          (table.remove pl.notes nearest)
          (let [pts (if (= rating "PERFECT") 100 (= rating "GOOD") 50 20)]
            (set pl.combo (+ pl.combo 1))
            (set pl.perfect-streak (if (= rating "PERFECT") (+ pl.perfect-streak 1) 0))
            (set pl.score (+ pl.score (* pts pl.combo))))
          (set pl.flow (min 100.0 (+ pl.flow (if (= rating "PERFECT") 15.0 8.0))))
          (set pl.punch (if (= rating "PERFECT") 0.25 0.12))
          (when (= (% pl.combo 10) 0) (beat.play-roar pl.beat))
          (when (and (> pl.perfect-streak 0) (= (% pl.perfect-streak 5) 0))
            (beat.play-applause pl.beat))
          (set pl.rating rating)
          (set pl.rating-color (if (= rating "PERFECT") pal.active pal.cobalt))
          (set pl.rating-timer 0.5)
          (when (and (= rating "PERFECT") (= pl.bboy.state "freeze"))
            (set pl.score (+ pl.score 50))
            (set pl.rating "FREEZE!+50")
            (set pl.rating-color pal.active)
            (set pl.rating-timer 0.6)
            (beat.play-applause pl.beat))
          (set pl.bboy.balance (min 100.0 (+ pl.bboy.balance 10.0))))))))

(fn trigger-miss [pl]
  (when (not= pl.bboy.state "crash")
    (set pl.combo 0)
    (set pl.perfect-streak 0)
    (set pl.flow (max 0.0 (- pl.flow 30.0)))
    (set pl.rating "MISS")
    (set pl.rating-color pal.terra)
    (set pl.rating-timer 0.5)
    (set pl.bboy.balance (max 0.0 (- pl.bboy.balance 8.0)))
    (when (<= pl.bboy.balance 0.0)
      (set pl.bboy.state "crash")
      (set pl.bboy.velocity 0.0)
      (set pl.rating "CRASHED")
      (set pl.rating-color pal.terra))))

(fn update-notes [pl dt]
  (set pl.notes (icollect [_ x (ipairs pl.notes)]
                  (let [x (- x (* pl.note-speed dt))]
                    (if (< x 10.0)
                        (do (trigger-miss pl) nil)
                        x)))))

(fn puff [pl x y vx vy]
  (table.insert pl.puffs {:x x :y y :vx vx :vy vy :life 0.5}))

(fn dust-at [pl]
  (let [b pl.bboy]
    (puff pl (- b.hips.x 12.0) 93.0 (* (- (love.math.random) 0.5) 40.0) (- (* (love.math.random) 50.0)))
    (puff pl (+ b.hips.x 12.0) 93.0 (* (- (love.math.random) 0.5) 40.0) (- (* (love.math.random) 50.0)))
    (puff pl b.hips.x 94.0 (* (- (love.math.random) 0.5) 30.0) (- (* (love.math.random) 40.0)))))

(fn on-state-change [pl to from]
  (when (or (in? to POWERS)
            (and (or (= to "idle") (= to "freeze")) (in? from POWERS)))
    (dust-at pl)))

(fn update-puffs [pl dt]
  (set pl.puffs (icollect [_ p (ipairs pl.puffs)]
                  (let [p {:x (+ p.x (* p.vx dt))
                           :y (+ p.y (* p.vy dt))
                           :vx (* p.vx 0.9)
                           :vy (+ p.vy (* 120.0 dt))
                           :life (- p.life dt)}]
                    (when (> p.life 0.0) p)))))

(fn update [pl dt held]
  (when (> pl.rating-timer 0.0)
    (set pl.rating-timer (- pl.rating-timer dt))
    (when (<= pl.rating-timer 0.0)
      (set pl.rating-color pal.cobalt)
      (set pl.rating (if (= pl.bboy.state "crash") "CRASHED" "READY"))))
  (when (> pl.punch 0.0)
    (set pl.punch (- pl.punch dt)))
  (set pl.flow (max 0.0 (- pl.flow (* dt 6.0))))
  (let [target (string.lower (. moves pl.selected))]
    (set pl.bboy (kin.update pl.bboy dt target held.z held.x held.dir)))
  (when (not= pl.bboy.state pl.last-state)
    (on-state-change pl pl.bboy.state pl.last-state)
    (set pl.last-state pl.bboy.state))
  (beat.update pl.beat dt)
  (let [j (kin.joints pl.bboy)]
    (when (> pl.flow 50.0)
      (table.insert pl.trail {:x j.head.x :y j.head.y})
      (when (> (length pl.trail) 6) (table.remove pl.trail 1))))
  (update-notes pl dt)
  (update-puffs pl dt))

(fn reset [pl]
  (set pl.score 0)
  (set pl.combo 0)
  (set pl.perfect-streak 0)
  (set pl.flow 0.0)
  (set pl.punch 0.0)
  (set pl.trail [])
  (set pl.puffs [])
  (set pl.last-state "idle")
  (set pl.notes [])
  (set pl.selected 1)
  (set pl.bboy (kin.new))
  (set pl.rating "READY")
  (set pl.rating-color pal.cobalt)
  (set pl.rating-timer 0.0)
  pl)

(fn press [pl key]
  (if (= key "r")
      (reset pl)
      (= key "up")
      (do (set pl.selected (+ (% (- pl.selected 2) (length moves)) 1))
          (assess pl))
      (= key "down")
      (do (set pl.selected (+ (% pl.selected (length moves)) 1))
          (assess pl))
      (or (= key "z") (= key "x"))
      (assess pl)))

(fn draw-notes [pl]
  (col pal.cobalt)
  (love.graphics.setLineWidth 1.0)
  (love.graphics.circle "fill" TARGET-X 12 4.0)
  (col pal.ink)
  (love.graphics.circle "line" TARGET-X 12 4.0)
  (love.graphics.line TARGET-X 3 TARGET-X 7)
  (love.graphics.line TARGET-X 17 TARGET-X 21)
  (each [_ x (ipairs pl.notes)]
    (col pal.terra)
    (love.graphics.rectangle "fill" (- x 2.0) 7.0 4.0 10.0)
    (col pal.ink)
    (love.graphics.rectangle "line" (- x 2.0) 7.0 4.0 10.0)))

(fn draw-puffs [pl]
  (each [_ p (ipairs pl.puffs)]
    (col pal.card)
    (love.graphics.circle "fill" p.x p.y (* 1.6 (/ p.life 0.5)))))

(fn draw [pl]
  (let [b pl.bboy
        s (+ 1.0 (* 0.08 (/ pl.punch 0.25)))]
    (col pal.paper)
    (love.graphics.rectangle "fill" 0 0 256 256)
    (panel 6 6 148 138 pal.paper)
    (panel 12 18 136 120 pal.card)
    (panel 6 148 148 74 pal.paper)
    (panel 158 6 92 216 pal.paper)
    (panel 6 226 244 24 pal.paper)
    (when (> s 1.0)
      (love.graphics.push)
      (love.graphics.translate 77.0 88.0)
      (love.graphics.scale s s)
      (love.graphics.translate -77.0 -88.0))
    (draw-puffs pl)
    (body.draw (kin.joints b) {:flow pl.flow :trail pl.trail})
    (when (> s 1.0)
      (love.graphics.pop))
    (love.graphics.setFont pl.f7)
    (col pal.ink)
    (txt "BREAK-8 CONSOLE" 10 8)
    (txt "KINEMATICS DEBUG" 10 150)
    (txt "ROUTINE DECK" 162 8)
    (love.graphics.setFont pl.f6)
    (col pal.muted)
    (txt "STATE" 12 162)
    (txt "VELOCITY" 12 175)
    (txt "BALANCE" 12 188)
    (txt "STABILITY" 12 201)
    (love.graphics.setFont pl.f7)
    (col pal.ink)
    (txt (string.upper b.state) 70 161)
    (txt (.. (math.floor b.velocity) "°/s") 70 174)
    (txt (.. (math.floor b.balance) "%") 70 187)
    (let [(st sc) (stability b)]
      (col sc)
      (txt st 70 200))
    (each [i m (ipairs moves)]
      (let [cy (+ 20 (* (- i 1) 22))]
        (if (= i pl.selected)
            (do (col pal.active)
                (love.graphics.rectangle "fill" 162 cy 84 18))
            (do (col pal.card)
                (love.graphics.rectangle "fill" 162 cy 84 18)))
        (col pal.ink)
        (love.graphics.setLineWidth 1.0)
        (love.graphics.rectangle "line" 162 cy 84 18)
        (love.graphics.setFont pl.f8)
        (if (= i pl.selected) (col pal.ink) (col pal.muted))
        (txt m 166 (+ cy 3))))
    (love.graphics.setFont pl.f8)
    (col pl.rating-color)
    (txt pl.rating 12 214)
    (col pal.ink)
    (txt (.. "SCORE: " pl.score) 158 214)
    (col pal.terra)
    (txt (.. "x" pl.combo) 95 214)
    (love.graphics.setFont pl.f6)
    (col pal.muted)
    (txt "FLOW" 12 232)
    (col pal.card)
    (love.graphics.rectangle "fill" 42 234 100 6)
    (col pal.active)
    (love.graphics.rectangle "fill" 42 234 (* pl.flow 1.0) 6)
    (col pal.ink)
    (love.graphics.setLineWidth 1.0)
    (love.graphics.rectangle "line" 42 234 100 6)
    (draw-notes pl)))

{:new new :update update :press press :draw draw}
