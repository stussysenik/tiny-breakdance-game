(local {:abs abs :min min :max max :floor floor} math)
(local pal (require :src.palette))
(local kin (require :src.kin))
(local beat (require :src.beat))
(local body (require :src.body))

(local moves ["IDLE" "WINDMILL" "FLARE" "HEADSPIN" "FREEZE"])
(local POWERS ["windmill" "flare" "headspin"])
(local RIVAL-SCRIPT ["windmill" "flare" "headspin" "idle" "freeze"])
(local HIT-RATES [nil 0.6 0.75 0.9 0.95])
(local STYLE-CAP 200.0)
(local TARGET-X 40.0)
(local SPAWN-X 220.0)
(local NOTE-DIST 180.0)
(local BARS 32)
(local BEATS-TOTAL (* BARS 4))
(local RANKS [["BREAK MASTER" 13000]
              ["POWER B-BOY" 8000]
              ["TOPROCKER" 4000]
              ["FRESH PRINCE" 1500]
              ["PAD BEGINNER" 0]])

(fn col [c] (love.graphics.setColor (unpack c)))
(fn col-a [c a] (love.graphics.setColor (. c 1) (. c 2) (. c 3) a))
(fn txt [str x y] (love.graphics.print str (* x 4) (* y 4)))
(fn panel [x y w h fill]
  (col fill)
  (love.graphics.rectangle "fill" x y w h)
  (col pal.ink)
  (love.graphics.setLineWidth 1.0)
  (love.graphics.rectangle "line" x y w h))
(fn blink? []
  (= (% (math.floor (* (love.timer.getTime) 3.0)) 2) 0))

(fn in? [needle hay]
  (accumulate [found false _ m (ipairs hay)] (or found (= m needle))))

(fn parse-best []
  (let [(ok s) (pcall love.filesystem.read "break8-best")]
    (if (and ok s)
        (let [a (icollect [v (s:gmatch "([%d]+)")] (tonumber v))]
          {:score (or (. a 1) 0) :combo (or (. a 2) 0)})
        {:score 0 :combo 0})))

(fn save-best [pl]
  (pcall (fn [] (love.filesystem.write "break8-best"
                                       (.. pl.score "\n" pl.top-combo)))))

(fn parse-rivals []
  (let [(ok s) (pcall love.filesystem.read "break8-rivals")]
    (if (and ok s)
        (let [n (tonumber (s:match "(%d+)"))]
          (if (and n (>= n 0) (<= n 4)) n 0))
        0)))

(fn save-rivals [pl]
  (pcall (fn [] (love.filesystem.write "break8-rivals" (tostring pl.rivals)))))

(fn float-up [pl t x y c]
  (table.insert pl.floats {:t t :x x :y y :c c :life 0.7}))

(fn reset [pl]
  (set pl.phase "play")
  (set pl.completed false)
  (set pl.new-best false)
  (set pl.score 0)
  (set pl.combo 0)
  (set pl.loop-count 1)
  (set pl.top-combo 0)
  (set pl.perfect-streak 0)
  (set pl.flow 0.0)
  (set pl.punch 0.0)
  (set pl.flash 0.0)
  (set pl.shake 0.0)
  (set pl.ring 0.0)
  (set pl.revive 0.0)
  (set pl.attract 0.0)
  (set pl.trail [])
  (set pl.puffs [])
  (set pl.floats [])
  (set pl.sparkles [])
  (set pl.crowd {:roar 0.0 :app 0.0 :miss 0.0})
  (set pl.bar 0)
  (set pl.used {})
  (set pl.last-state "idle")
  (set pl.notes [])
  (set pl.battle nil)
  (set pl.battle-result nil)
  (set pl.selected 1)
  (set pl.bboy (kin.new))
  (set pl.beat.tick 0.0)
  (set pl.beat.count 0)
  (set pl.rating "READY")
  (set pl.rating-color pal.cobalt)
  (set pl.rating-timer 0.0)
  pl)

(fn new []
  (let [best (parse-best)
        pl {:bboy (kin.new)
            :phase "title"
            :completed false
            :new-best false
            :best best.score
            :best-combo best.combo
            :rivals (parse-rivals)
            :battle nil
            :battle-result nil
            :selected 1
            :score 0
            :combo 0
            :top-combo 0
            :perfect-streak 0
            :flow 0.0
            :punch 0.0
            :loop-count 1
            :trail []
            :puffs []
            :floats []
            :flash 0.0
            :flash-c pal.active
            :shake 0.0
            :crowd {:roar 0.0 :app 0.0 :miss 0.0}
            :bar 0
            :used {}
            :revive 0.0
            :attract 0.0
            :ring 0.0
            :sparkles []
            :last-state "idle"
            :notes []
            :note-speed 0.0
            :rating "READY"
            :rating-color pal.cobalt
            :rating-timer 0.0
            :f64 (love.graphics.newFont 64)
            :f32 (love.graphics.newFont 32)
            :f28 (love.graphics.newFont 28)
            :f24 (love.graphics.newFont 24)}
        be (beat.new 120.0)]
    (set pl.beat be)
    (set be.on-beat (fn [_] (when (and (or (= pl.phase "play") (= pl.phase "battle"))
                                       (not= pl.bboy.state "crash"))
                              (table.insert pl.notes SPAWN-X)
                              (when (and (> pl.combo 0) (= (% pl.combo 10) 0))
                                (beat.play-roar be)
                                (table.insert pl.notes SPAWN-X)))
                          (when (= pl.phase "battle")
                            (let [b pl.battle]
                              (when (and (not= b.rival.state "crash")
                                         (not= b.rival.state "idle")
                                         (< (love.math.random) (. HIT-RATES b.opp)))
                                (set b.rival-style (+ b.rival-style 8.0))
                                (let [j (kin.joints b.rival)]
                                  (float-up pl "+8" (+ j.head.x 8.0) (- j.head.y 6.0)
                                            pal.terra)))))))
    (set pl.note-speed (/ NOTE-DIST be.interval))
    pl))

(fn stability [b]
  (if (= b.state "crash") (values "DESTROYED" pal.terra)
      (> b.balance 75) (values "PERFECT" pal.ink)
      (> b.balance 40) (values "STABLE" pal.ink)
      (values "FALLING!" pal.terra)))

(fn puff [pl x y vx vy]
  (table.insert pl.puffs {:x x :y y :vx vx :vy vy :life 0.5}))

(fn dust-at [pl]
  (let [b pl.bboy]
    (puff pl (- b.hips.x 12.0) 93.0 (* (- (love.math.random) 0.5) 40.0) (- (* (love.math.random) 50.0)))
    (puff pl (+ b.hips.x 12.0) 93.0 (* (- (love.math.random) 0.5) 40.0) (- (* (love.math.random) 50.0)))
    (puff pl b.hips.x 94.0 (* (- (love.math.random) 0.5) 30.0) (- (* (love.math.random) 40.0)))))

(fn sparkle-up [pl x y c]
  (table.insert pl.sparkles {:x x :y y
                             :vx (* (- (love.math.random) 0.5) 46.0)
                             :vy (- (* (love.math.random) 40.0))
                             :c c
                             :life 0.45}))

(fn count-used [pl]
  (accumulate [n 0 k _ (pairs pl.used)]
    (+ n (if (or (= k "idle") (= k "crash")) 0 1))))

(fn rank-of [pl]
  (var out "PAD BEGINNER")
  (each [_ r (ipairs RANKS)]
    (when (>= pl.score (. r 2)) (set out (. r 1))))
  out)

(fn go-over [pl completed]
  (set pl.phase "over")
  (set pl.completed completed)
  (set pl.notes [])
  (set pl.rating (if completed "SET COMPLETE" "CRASHED"))
  (set pl.rating-color (if completed pal.active pal.terra))
  (set pl.crowd.app (if completed 1.0 0.0))
  (set pl.crowd.miss (if completed 0.0 1.0))
  (when (> pl.score pl.best)
    (set pl.best pl.score)
    (set pl.best-combo pl.top-combo)
    (set pl.new-best true)
    (save-best pl)))

(fn ring-up [pl]
  (set pl.ring 0.3))

(fn revive [pl]
  (set pl.bboy (kin.new))
  (set pl.bboy.balance 60.0)
  (set pl.combo 0)
  (set pl.perfect-streak 0)
  (set pl.rating "OUCH!")
  (set pl.rating-color pal.terra)
  (set pl.rating-timer 1.0)
  (set pl.revive 0.0)
  (dust-at pl))

(fn assess [pl]
  (when (and (or (= pl.phase "play") (= pl.phase "battle"))
             (not= pl.bboy.state "crash"))
    (let [rating (beat.rate-tap pl.beat)
          j (kin.joints pl.bboy)]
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
            (set pl.top-combo (max pl.top-combo pl.combo))
            (set pl.perfect-streak (if (= rating "PERFECT") (+ pl.perfect-streak 1) 0))
            (set pl.score (+ pl.score (* pts pl.combo)))
            (float-up pl (.. "+" (* pts pl.combo)) (+ j.head.x 8.0) (- j.head.y 6.0)
                      (if (= rating "PERFECT") pal.active pal.cobalt)))
          (set pl.flow (min 100.0 (+ pl.flow (if (= rating "PERFECT") 15.0 8.0))))
          (when (= pl.phase "battle")
            (set pl.battle.style (+ pl.battle.style
                                    (if (= rating "PERFECT") 10.0 (= rating "GOOD") 6.0 3.0))))
          (set pl.punch (if (= rating "PERFECT") 0.25 0.12))
          (set pl.flash 0.18)
          (set pl.flash-c (if (= rating "PERFECT") pal.active pal.cobalt))
          (when (= rating "PERFECT")
            (ring-up pl)
            (sparkle-up pl j.head.x (- j.head.y 4.0) pal.active)
            (sparkle-up pl (+ j.head.x 4.0) (+ j.head.y 2.0) pal.cobalt)
            (sparkle-up pl (- j.head.x 5.0) (+ j.head.y 1.0) pal.cobalt)
            (sparkle-up pl j.hips.x (- j.hips.y 3.0) pal.active))
          (when (= (% pl.combo 10) 0)
            (beat.play-roar pl.beat)
            (set pl.crowd.roar 1.0))
          (when (and (> pl.perfect-streak 0) (= (% pl.perfect-streak 5) 0))
            (beat.play-applause pl.beat)
            (set pl.crowd.app 1.0))
          (set pl.rating rating)
          (set pl.rating-color (if (= rating "PERFECT") pal.active pal.cobalt))
          (set pl.rating-timer 0.5)
          (when (and (= rating "PERFECT") (= pl.bboy.state "freeze"))
            (set pl.score (+ pl.score 50))
            (set pl.rating "FREEZE!+50")
            (set pl.rating-color pal.active)
            (set pl.rating-timer 0.6)
            (beat.play-applause pl.beat)
            (set pl.crowd.app 1.0)
            (float-up pl "+50" (+ j.head.x 8.0) (- j.head.y 14.0) pal.terra))
          (set pl.bboy.balance (min 100.0 (+ pl.bboy.balance 12.0))))))))

(fn trigger-miss [pl]
  (when (and (or (= pl.phase "play") (= pl.phase "battle"))
             (not= pl.bboy.state "crash"))
    (set pl.combo 0)
    (set pl.perfect-streak 0)
    (set pl.flow (max 0.0 (- pl.flow 30.0)))
    (set pl.rating "MISS")
    (set pl.rating-color pal.terra)
    (set pl.rating-timer 0.5)
    (set pl.crowd.miss 1.0)
    (set pl.flash 0.12)
    (set pl.flash-c pal.terra)
    (float-up pl "MISS" 96.0 56.0 pal.terra)
    (set pl.bboy.balance (max 0.0 (- pl.bboy.balance 6.0)))
    (when (<= pl.bboy.balance 0.0)
      (set pl.shake 0.35)
      (set pl.bboy.state "crash")
      (set pl.bboy.velocity 0.0)
      (set pl.crowd.miss 1.0))))

(fn update-notes [pl dt]
  (set pl.notes (icollect [_ x (ipairs pl.notes)]
                  (let [x (- x (* pl.note-speed dt))]
                    (if (< x 10.0)
                        (do (trigger-miss pl) nil)
                        x)))))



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

(fn update-actor [pl dt target held diff-mult]
  (set pl.bboy (kin.update pl.bboy dt target held.z held.x held.dir diff-mult))
  (when (not= pl.bboy.state pl.last-state)
    (on-state-change pl pl.bboy.state pl.last-state)
    (tset pl.used pl.bboy.state true)
    (set pl.last-state pl.bboy.state)))

(fn update-play [pl dt held]
  (let [diff-mult (+ 1.0 (* (- (or pl.loop-count 1) 1) 0.20))]
    (update-actor pl dt (string.lower (. moves pl.selected)) held diff-mult)
    (when (= pl.bboy.state "crash")
      (set pl.shake 0.35)
      (set pl.revive (+ pl.revive dt))
      (when (> pl.revive 1.3)
        (revive pl)))
    (beat.update pl.beat dt)
    (when (>= pl.beat.count BEATS-TOTAL)
      ;; Infinite routine loop wrap-around
      (set pl.loop-count (+ (or pl.loop-count 1) 1))
      (set pl.beat.count 0)
      (set pl.beat.tick 0.0)
      (let [new-bpm (+ 120.0 (* (- pl.loop-count 1) 8.0))]
        (set pl.beat.bpm new-bpm)
        (set pl.beat.interval (/ 60.0 new-bpm))
        (set pl.note-speed (/ NOTE-DIST pl.beat.interval)))
      (float-up pl (.. "LOOP " pl.loop-count "!") 77.0 40.0 pal.active)
      (beat.play-roar pl.beat)
      (set pl.crowd.roar 1.0))
    (set pl.bar (min BARS (+ (floor (/ (- pl.beat.count 1) 4)) 1)))
    (let [j (kin.joints pl.bboy)]
      (when (> pl.flow 50.0)
        (table.insert pl.trail {:x j.head.x :y j.head.y})
        (when (> (length pl.trail) 6) (table.remove pl.trail 1))))
    (update-notes pl dt)))

(fn start-battle [pl]
  (reset pl)
  (set pl.phase "battle")
  (let [r (kin.new)]
    (set r.x 115.0)
    (set pl.battle {:round 1 :won 0 :style 0.0 :rival-style 0.0
                    :opp (min 4 (+ pl.rivals 1)) :rival r})))

(fn battle-over [pl win]
  (set pl.phase "over")
  (set pl.completed win)
  (set pl.notes [])
  (set pl.rating (if win "RIVAL DEFEATED" "RIVAL WINS"))
  (set pl.rating-color (if win pal.active pal.terra))
  (set pl.crowd.app (if win 1.0 0.0))
  (set pl.crowd.miss (if win 0.0 1.0))
  (set pl.battle-result {:win win :rounds pl.battle.won})
  (when win
    (set pl.score (+ pl.score 5000))
    (when (> pl.battle.opp pl.rivals)
      (set pl.rivals pl.battle.opp)
      (save-rivals pl))
    (when (> pl.score pl.best)
      (set pl.best pl.score)
      (set pl.best-combo pl.top-combo)
      (set pl.new-best true)
      (save-best pl))))

(fn round-end [pl]
  (when (> pl.battle.style pl.battle.rival-style)
    (set pl.battle.won (+ pl.battle.won 1)))
  (if (>= pl.battle.round 3)
      (battle-over pl (>= pl.battle.won 2))
      (do (set pl.battle.round (+ pl.battle.round 1))
          (set pl.battle.style 0.0)
          (set pl.battle.rival-style 0.0)
          (set pl.notes []))))

(fn update-battle [pl dt held]
  (update-actor pl dt (string.lower (. moves pl.selected)) held 1.0)
  (when (= pl.bboy.state "crash")
    (set pl.shake 0.35)
    (set pl.revive (+ pl.revive dt))
    (when (> pl.revive 1.3)
      (revive pl)))
  (let [b pl.battle
        bar (+ (floor (/ (- pl.beat.count 1) 4)) 1)
        target (. RIVAL-SCRIPT (+ (% bar 5) 1))]
    (set b.rival (kin.update b.rival dt target true false 1 1.0))
    (set b.style (max 0.0 (- b.style (* dt 2.5))))
    (set b.rival-style (max 0.0 (- b.rival-style (* dt 2.5)))))
  (beat.update pl.beat dt)
  (when (>= pl.beat.count (* 32 pl.battle.round))
    (round-end pl))
  (set pl.bar (min BARS (+ (floor (/ (- pl.beat.count 1) 4)) 1)))
  (let [j (kin.joints pl.bboy)]
    (when (> pl.flow 50.0)
      (table.insert pl.trail {:x j.head.x :y j.head.y})
      (when (> (length pl.trail) 6) (table.remove pl.trail 1))))
  (update-notes pl dt))

(fn update [pl dt held]
  (when (> pl.rating-timer 0.0)
    (set pl.rating-timer (- pl.rating-timer dt))
    (when (<= pl.rating-timer 0.0)
      (set pl.rating-color pal.cobalt)
      (set pl.rating (if (= pl.bboy.state "crash") "OUCH!" "READY"))))
  (when (> pl.punch 0.0)
    (set pl.punch (- pl.punch dt)))
  (when (> pl.flash 0.0)
    (set pl.flash (- pl.flash dt)))
  (when (> pl.shake 0.0)
    (set pl.shake (- pl.shake dt)))
  (when (> pl.ring 0.0)
    (set pl.ring (- pl.ring dt)))
  (set pl.flow (max 0.0 (- pl.flow (* dt 6.0))))
  (set pl.crowd.roar (max 0.0 (- pl.crowd.roar (* dt 1.2))))
  (set pl.crowd.app (max 0.0 (- pl.crowd.app (* dt 1.5))))
  (set pl.crowd.miss (max 0.0 (- pl.crowd.miss (* dt 1.5))))
  (set pl.sparkles (icollect [_ s (ipairs pl.sparkles)]
                     (let [s {:x (+ s.x (* s.vx dt))
                              :y (+ s.y (* s.vy dt))
                              :vx (* s.vx 0.92)
                              :vy (* s.vy 0.92)
                              :c s.c
                              :life (- s.life dt)}]
                       (when (> s.life 0.0) s))))
  (set pl.floats (icollect [_ f (ipairs pl.floats)]
                   (let [f {:t f.t :x f.x :y (- f.y (* 16.0 dt)) :c f.c :life (- f.life dt)}]
                     (when (> f.life 0.0) f))))
  (if (= pl.phase "title")
      (do (set pl.attract (+ pl.attract dt))
          (when (> pl.attract 3.0)
            (set pl.attract 0.0)
            (set pl.selected (+ (% pl.selected 5) 1)))
          (update-actor pl dt "idle" held 1.0))
      (= pl.phase "play")
      (update-play pl dt held)
      (= pl.phase "battle")
      (update-battle pl dt held))
  (update-puffs pl dt))

(fn title [pl]
  (set pl.phase "title")
  (set pl.bboy (kin.new))
  (set pl.last-state "idle")
  (set pl.notes [])
  (set pl.trail [])
  (set pl.puffs [])
  (set pl.floats [])
  (set pl.sparkles [])
  (set pl.crowd {:roar 0.0 :app 0.0 :miss 0.0})
  (set pl.attract 0.0)
  (set pl.rating "READY")
  (set pl.rating-color pal.cobalt)
  (set pl.rating-timer 0.0)
  (set pl.battle nil)
  (set pl.battle-result nil)
  (set pl.beat.tick 0.0)
  (set pl.beat.count 0)
  pl)

(fn press [pl key]
  (if (= key "escape")
      (love.event.quit)
      (= pl.phase "title")
      (if (= key "z")
          (reset pl)
          (= key "x")
          (start-battle pl))
      (= pl.phase "battle")
      (when (= key "r") (title pl))
      (= pl.phase "over")
      (if (or (= key "z") (= key "x"))
          (if pl.battle-result (start-battle pl) (reset pl))
          (= key "r")
          (title pl))
      (= key "r")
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
  (let [p (/ pl.beat.tick pl.beat.interval)]
    (col pal.cobalt)
    (love.graphics.setLineWidth 1.0)
    (love.graphics.circle "fill" TARGET-X 12 (+ 5.0 (* p 2.0)))
    (col pal.ink)
    (love.graphics.circle "line" TARGET-X 12 (+ 5.0 (* p 2.0)))
    (love.graphics.line TARGET-X 2 TARGET-X 6)
    (love.graphics.line TARGET-X 18 TARGET-X 22)
    (var near 999.0)
    (each [_ x (ipairs pl.notes)]
      (set near (min near (abs (- x TARGET-X))))
      (col pal.terra)
      (love.graphics.rectangle "fill" (- x 3.0) 6.0 6.0 12.0)
      (col pal.ink)
      (love.graphics.rectangle "line" (- x 3.0) 6.0 6.0 12.0))
    (when (< near 60.0)
      (love.graphics.setFont pl.f24)
      (col pal.cobalt)
      (txt "HIT Z!" 26 (+ 0.0 (* (math.sin (* (love.timer.getTime) 12.0)) 2.0))))))

(fn draw-puffs [pl]
  (each [_ p (ipairs pl.puffs)]
    (col pal.card)
    (love.graphics.circle "fill" p.x p.y (* 1.6 (/ p.life 0.5)))))

(fn draw-floats [pl]
  (love.graphics.setFont pl.f28)
  (each [_ f (ipairs pl.floats)]
    (col-a f.c (math.min 1.0 (* (/ f.life 0.7) 2.0)))
    (txt f.t f.x f.y)))

(fn draw-sparkles [pl]
  (each [_ s (ipairs pl.sparkles)]
    (col-a s.c (math.min 1.0 (* (/ s.life 0.45) 2.0)))
    (love.graphics.rectangle "fill" (- s.x 1.0) (- s.y 1.0) 2.0 2.0)))

(fn draw-stage [pl s]
  (let [b pl.bboy
        j (kin.joints b)]
    (when (> pl.shake 0.0)
      (love.graphics.push)
      (love.graphics.translate (* (- (love.math.random) 0.5) pl.shake 10.0)
                               (* (- (love.math.random) 0.5) pl.shake 10.0)))
    (panel 6 6 148 138 pal.paper)
    (panel 12 18 136 120 pal.card)
    (body.crowd {:phase (if (= pl.phase "play") (/ pl.beat.tick pl.beat.interval) 0.0)
                 :roar pl.crowd.roar
                 :app pl.crowd.app
                 :miss pl.crowd.miss
                 :hype pl.flow})
    (when (or (= pl.phase "play") (= pl.phase "battle"))
      (let [p (/ pl.beat.tick pl.beat.interval)]
        (col-a pal.active (* (- 1.0 p) 0.22))
        (love.graphics.circle "line" j.hips.x j.hips.y (+ 13.0 (* p 9.0)))))
    (when (> pl.ring 0.0)
      (let [t (- 0.3 pl.ring)]
        (col-a pal.active (* (- 1.0 (/ pl.ring 0.3)) 0.55))
        (love.graphics.circle "line" j.hips.x j.hips.y (+ 8.0 (* t 34.0)))))
    (when (> s 1.0)
      (love.graphics.push)
      (love.graphics.translate 77.0 88.0)
      (love.graphics.scale s s)
      (love.graphics.translate -77.0 -88.0))
    (draw-puffs pl)
    (draw-sparkles pl)
    (body.draw j {:flow pl.flow
                  :trail pl.trail
                  :velocity b.velocity
                  :state b.state
                  :phase b.phase})
    (when pl.battle
      (let [r pl.battle.rival]
        (body.draw (kin.joints r) {:velocity r.velocity
                                   :state r.state
                                   :phase r.phase
                                   :hood pal.terra
                                   :band pal.ink
                                   :legs pal.ink})))
    (when (> s 1.0)
      (love.graphics.pop))
    (draw-floats pl)
    (when pl.battle
      (col pal.card)
      (love.graphics.rectangle "fill" 14 133 60 3)
      (col pal.active)
      (love.graphics.rectangle "fill" 14 133 (* (min 1.0 (/ pl.battle.style STYLE-CAP)) 60) 3)
      (col pal.card)
      (love.graphics.rectangle "fill" 80 133 60 3)
      (col pal.terra)
      (love.graphics.rectangle "fill" 80 133 (* (min 1.0 (/ pl.battle.rival-style STYLE-CAP)) 60) 3))
    (when (> pl.flash 0.0)
      (col-a pl.flash-c (* pl.flash 0.35))
      (love.graphics.rectangle "fill" 12 18 136 120))
    (when (> pl.shake 0.0)
      (love.graphics.pop))))

(fn draw-debug [pl]
  (let [b pl.bboy]
    (panel 6 148 148 74 pal.paper)
    (love.graphics.setFont pl.f28)
    (col pal.ink)
    (txt "KINEMATICS DEBUG" 10 150)
    (love.graphics.setFont pl.f24)
    (col pal.muted)
    (txt "STATE" 12 162)
    (txt "VELOCITY" 12 175)
    (txt "BALANCE" 12 188)
    (txt "STABILITY" 12 201)
    (love.graphics.setFont pl.f28)
    (col pal.ink)
    (txt (string.upper b.state) 70 161)
    (txt (.. (math.floor b.velocity) "°/s") 70 174)
    (txt (.. (math.floor b.balance) "%") 70 187)
    (let [(st sc) (stability b)]
      (col sc)
      (txt st 70 200))
    (love.graphics.setFont pl.f32)
    (col pl.rating-color)
    (txt pl.rating 12 214)
    (col pal.ink)
    (txt (.. "SCORE: " pl.score) 158 214)
    (col pal.terra)
    (txt (.. "x" pl.combo) 95 214)))

(fn draw-deck [pl]
  (panel 158 6 92 216 pal.paper)
  (love.graphics.setFont pl.f28)
  (col pal.ink)
  (txt "ROUTINE DECK" 162 8)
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
      (love.graphics.setFont pl.f32)
      (if (= i pl.selected) (col pal.ink) (col pal.muted))
      (txt m 166 (+ cy 3)))))

(fn draw-beat-row [pl]
  (panel 6 226 244 24 pal.paper)
  (love.graphics.setFont pl.f24)
  (col pal.muted)
  (txt "FLOW" 12 232)
  (col pal.card)
  (love.graphics.rectangle "fill" 42 234 100 6)
  (col pal.active)
  (love.graphics.rectangle "fill" 42 234 (* pl.flow 1.0) 6)
  (if pl.battle
      (do (col pal.muted)
          (txt (.. "ROUND " pl.battle.round "/3") 12 241)
          (col pal.terra)
          (txt (if (> pl.battle.opp 3) "ACE" (.. "RIVAL " pl.battle.opp)) 150 241))
      (do (col (if (> (or pl.loop-count 1) 1) pal.active pal.muted))
          (txt (if (> (or pl.loop-count 1) 1) (.. "LOOP " pl.loop-count) "ROUTINE") 12 241)
          (txt (.. pl.bar "/" BARS) 150 241)
          (col pal.card)
          (love.graphics.rectangle "fill" 42 242 100 5)
          (col pal.cobalt)
          (love.graphics.rectangle "fill" 42 242 (* (/ pl.bar BARS) 100.0) 5)))
  (col pal.ink)
  (love.graphics.setLineWidth 1.0)
  (love.graphics.rectangle "line" 42 234 100 6)
  (when (not pl.battle)
    (love.graphics.rectangle "line" 42 242 100 5))
  (when (or (= pl.phase "play") (= pl.phase "battle"))
    (draw-notes pl)))

(fn draw-title [pl]
  (col-a pal.paper 0.86)
  (love.graphics.rectangle "fill" 12 18 136 120)
  (love.graphics.setFont pl.f64)
  (col pal.ink)
  (txt "BREAK-8" 42 30)
  (love.graphics.setFont pl.f24)
  (col pal.muted)
  (txt "BREAKDANCE ENGINE" 62 54)
  (love.graphics.setFont pl.f28)
  (col pal.ink)
  (txt "Z TORQUE" 30 72)
  (txt "X FREEZE" 92 72)
  (txt "UP/DOWN DECK" 30 84)
  (txt "LEFT/RIGHT LEAN" 30 96)
  (txt "X RIVAL" 30 108)
  (for [i 1 4]
    (let [sx (+ 112 (* (- i 1) 12))]
      (col (if (< i pl.rivals) pal.active
               (= i pl.rivals) pal.cobalt
               pal.muted))
      (love.graphics.rectangle "fill" sx 108 6 6)))
  (txt (.. "BEST " pl.best) 30 120)
  (when (blink?)
    (col pal.cobalt)
    (txt "PRESS Z TO START" 30 132)))

(fn draw-over [pl]
  (col-a pal.paper 0.8)
  (love.graphics.rectangle "fill" 12 18 136 120)
  (love.graphics.setFont pl.f32)
  (let [won (or pl.completed (> (or pl.loop-count 1) 1))]
    (col (if won pal.cobalt pal.terra))
    (txt (if won "SET COMPLETE" "CRASHED") 42 30))
  (love.graphics.setFont pl.f64)
  (col (if (>= pl.score 13000) pal.active pal.ink))
  (txt (rank-of pl) 30 44)
  (love.graphics.setFont pl.f28)
  (col pal.ink)
  (txt (.. "SCORE " pl.score) 30 70)
  (txt (.. "COMBO x" pl.top-combo "  L" (or pl.loop-count 1)) 30 82)
  (txt (.. "MOVES " (count-used pl)) 30 94)
  (when pl.new-best
    (col pal.active)
    (txt "NEW HIGH SCORE!" 30 106))
  (col pal.ink)
  (txt (.. "BEST " pl.best) 30 118)
  (when (blink?)
    (col pal.cobalt)
    (txt "Z RETRY  R TITLE" 30 132)))

(fn draw [pl]
  (let [s (+ 1.0 (* 0.08 (/ pl.punch 0.25)))]
    (col pal.paper)
    (love.graphics.rectangle "fill" 0 0 256 256)
    (draw-stage pl s)
    (draw-debug pl)
    (draw-deck pl)
    (draw-beat-row pl)
    (if (= pl.phase "title")
        (draw-title pl)
        (= pl.phase "over")
        (draw-over pl))))

{:new new :update update :press press :draw draw :reset reset :title title :go-over go-over}
