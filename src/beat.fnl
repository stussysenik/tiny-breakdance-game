(local {:abs abs} math)
(local SAMPLE-RATE 44100.0)

(fn make-sound [samples f]
  (let [sd (love.sound.newSoundData samples SAMPLE-RATE 16 1)]
    (for [i 0 (- samples 1)]
      (sd:setSample i (f (/ i SAMPLE-RATE))))
    (love.audio.newSource sd)))

(fn make-kick []
  (make-sound 6615
              (fn [t]
                (let [freq (- 140.0 (* (/ t 0.15) 95.0))
                      vol (- 1.0 (/ t 0.15))]
                  (* (math.sin (* t freq (* 2 math.pi))) vol 0.6)))))

(fn make-snare []
  (make-sound 4410
              (fn [t]
                (let [vol (^ (- 1.0 (/ t 0.10)) 2.0)]
                  (* (- (* (love.math.random) 2.0) 1.0) vol 0.35)))))

(fn make-roar []
  (make-sound 44100
              (fn [t]
                (let [vol (* (math.min 1.0 (* t 2.5))
                             (math.max 0.0 (- 1.0 (* t 1.2))))]
                  (* (- (* (love.math.random) 2.0) 1.0) vol 0.28)))))

(fn make-applause []
  (make-sound 30870
              (fn [t]
                (let [env (math.max 0.0 (- 1.0 (/ t 0.7)))
                      pulse (if (> (love.math.random) 0.8) 1.0 0.06)]
                  (* (* (- (* (love.math.random) 2.0) 1.0) 0.4) pulse env)))))

(fn new [bpm]
  (let [be {:bpm bpm
            :interval (/ 60.0 bpm)
            :tick 0.0
            :count 0
            :on-beat nil
            :kick nil
            :snare nil
            :roar nil
            :applause nil}
        (ok-kick kick) (pcall make-kick)
        (ok-snare snare) (pcall make-snare)
        (ok-roar roar) (pcall make-roar)
        (ok-applause applause) (pcall make-applause)]
    (tset be :kick (and ok-kick kick))
    (tset be :snare (and ok-snare snare))
    (tset be :roar (and ok-roar roar))
    (tset be :applause (and ok-applause applause))
    be))

(fn play-kick [be]
  (when be.kick
    (be.kick:stop)
    (be.kick:play)))

(fn play-snare [be]
  (when be.snare
    (be.snare:stop)
    (be.snare:play)))

(fn play-roar [be]
  (when be.roar
    (be.roar:stop)
    (be.roar:play)))

(fn play-applause [be]
  (when be.applause
    (be.applause:stop)
    (be.applause:play)))

(fn update [be dt]
  (set be.tick (+ be.tick dt))
  (while (>= be.tick be.interval)
    (set be.tick (- be.tick be.interval))
    (set be.count (+ be.count 1))
    (let [bm (+ (% (- be.count 1) 4) 1)]
      (if (or (= bm 1) (= bm 3)) (play-kick be) (play-snare be))
      (when be.on-beat (be.on-beat be.count)))))

(fn accuracy [be]
  (let [half (/ be.interval 2.0)]
    (if (< be.tick half) be.tick (- be.tick be.interval))))

(fn rate-tap [be]
  (let [a (abs (accuracy be))]
    (if (<= a 0.075) "PERFECT"
        (<= a 0.155) "GOOD"
        (<= a 0.24) "OK"
        "MISS")))

{:new new :update update :rate-tap rate-tap
 :play-roar play-roar :play-applause play-applause}
