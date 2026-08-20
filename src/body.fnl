(local pal (require :src.palette))
(local {:min min :max max :sin sin :cos cos :abs abs} math)

(fn col [c] (love.graphics.setColor (unpack c)))
(fn col-a [c a] (love.graphics.setColor (. c 1) (. c 2) (. c 3) a))
(fn seg [x1 y1 x2 y2 w]
  (love.graphics.setLineWidth w)
  (love.graphics.line x1 y1 x2 y2))
(fn node [x y r] (love.graphics.circle "fill" x y r))

(fn trail [ts]
  (let [n (max 1 (length ts))]
    (each [i t (ipairs ts)]
      (col-a pal.cobalt (* 0.4 (/ i n)))
      (node t.x t.y (* 1.6 (- 1.3 (* 0.6 (/ i n))))))))

(fn speed-lines [x y v]
  (let [l (min 12.0 (* (/ v 90.0) 3.0))]
    (when (> l 2.0)
      (col-a pal.cobalt 0.35)
      (love.graphics.rectangle "fill" (- x l 4.0) (- y 7.0) l 1.0)
      (love.graphics.rectangle "fill" (- x l 2.0) (- y 2.0) l 1.0)
      (love.graphics.rectangle "fill" (- x l 4.0) (+ y 3.0) l 1.0))))

(fn shoe [x y]
  (col pal.paper)
  (love.graphics.rectangle "fill" (- x 3.0) (- y 2.0) 7.0 3.0)
  (col pal.terra)
  (love.graphics.rectangle "fill" (- x 3.0) (- y 0.6) 7.0 1.4)
  (col pal.ink)
  (love.graphics.setLineWidth 1.0)
  (love.graphics.rectangle "line" (- x 3.0) (- y 2.0) 7.0 3.0))

(fn eyes [hx hy state phase]
  (local blink (< (% (* phase 2.0) 2.0) 0.12))
  (match state
    "crash"
    (do (col pal.ink)
        (love.graphics.setLineWidth 1.0)
        (love.graphics.line (- hx 3.0) (- hy 2.0) (- hx 1.0) hy)
        (love.graphics.line (- hx 1.0) (- hy 2.0) (- hx 3.0) hy)
        (love.graphics.line (+ hx 1.0) (- hy 2.0) (+ hx 3.0) hy)
        (love.graphics.line (+ hx 3.0) (- hy 2.0) (+ hx 1.0) hy))
    "freeze"
    (do (col pal.ink)
        (love.graphics.setLineWidth 1.0)
        (love.graphics.line (- hx 2.5) (- hy 0.5) (- hx 0.5) (- hy 0.5))
        (love.graphics.line (+ hx 0.5) (- hy 0.5) (+ hx 2.5) (- hy 0.5)))
    _
    (do (when (not blink)
          (col pal.ink)
          (node (- hx 2.2) hy 0.9)
          (node (+ hx 2.2) hy 0.9)
          (col pal.ink)
          (love.graphics.setLineWidth 1.0)
          (love.graphics.line (- hx 1.2) (+ hy 2.6) (+ hx 1.2) (+ hy 2.6))))))

(fn head [hx hy state phase headband-color]
  (col pal.paper)
  (node hx hy 6.5)
  (col pal.ink)
  (love.graphics.setLineWidth 1.0)
  (love.graphics.circle "line" hx hy 6.5)
  (col headband-color)
  (love.graphics.rectangle "fill" (- hx 6.5) (- hy 3.6) 13.0 2.0)
  (col pal.cobalt)
  (love.graphics.rectangle "fill" (+ hx 4.5) (- hy 2.8) 2.0
                           (+ 3.0 (* (sin (* phase 6.0)) 1.2)))
  (eyes hx hy state phase))

(fn sweat [hx hy phase]
  (let [y (- hy 4.0 (* (sin (* phase 4.0)) 1.5))]
    (col pal.cobalt)
    (love.graphics.rectangle "fill" (+ hx 6.5) y 1.5 3.0)))

(fn draw [j opts]
  (let [flow (or (and opts opts.flow) 0.0)
        ts (or (and opts opts.trail) [])
        v (or (and opts opts.velocity) 0.0)
        st (or (and opts opts.state) "idle")
        ph (or (and opts opts.phase) 0.0)
        hood (or (and opts opts.hood) pal.active)
        headband-color (or (and opts opts.band) pal.active)
        legs (or (and opts opts.legs) pal.cobalt)
        hx (. j :head :x)
        hy (. j :head :y)
        nx (. j :neck :x)
        ny (. j :neck :y)
        hip (. j :hips)
        jx hip.x
        jy hip.y]
    (trail ts)
    (speed-lines jx jy v)
    (col pal.card)
    (seg 13 32 jx jy 1.0)
    (seg 141 32 jx jy 1.0)
    (col pal.card)
    (love.graphics.rectangle "fill" 28 95 120 7)
    (col pal.ink)
    (love.graphics.rectangle "line" 28 95 120 7)
    (col hood)
    (seg jx jy nx ny 6.0)
    (col hood)
    (seg (. j :l-shoulder :x) (. j :l-shoulder :y) (. j :l-elbow :x) (. j :l-elbow :y) 3.0)
    (seg (. j :l-elbow :x) (. j :l-elbow :y) (. j :l-hand :x) (. j :l-hand :y) 3.0)
    (seg (. j :r-shoulder :x) (. j :r-shoulder :y) (. j :r-elbow :x) (. j :r-elbow :y) 3.0)
    (seg (. j :r-elbow :x) (. j :r-elbow :y) (. j :r-hand :x) (. j :r-hand :y) 3.0)
    (col legs)
    (seg (. j :l-hip :x) (. j :l-hip :y) (. j :l-knee :x) (. j :l-knee :y) 4.0)
    (seg (. j :l-knee :x) (. j :l-knee :y) (. j :l-foot :x) (. j :l-foot :y) 4.0)
    (seg (. j :r-hip :x) (. j :r-hip :y) (. j :r-knee :x) (. j :r-knee :y) 4.0)
    (seg (. j :r-knee :x) (. j :r-knee :y) (. j :r-foot :x) (. j :r-foot :y) 4.0)
    (col hood)
    (node (. j :l-hand :x) (. j :l-hand :y) 2.2)
    (node (. j :r-hand :x) (. j :r-hand :y) 2.2)
    (col pal.ink)
    (love.graphics.setLineWidth 1.0)
    (love.graphics.circle "line" (. j :l-hand :x) (. j :l-hand :y) 2.2)
    (love.graphics.circle "line" (. j :r-hand :x) (. j :r-hand :y) 2.2)
    (shoe (. j :l-foot :x) (. j :l-foot :y))
    (shoe (. j :r-foot :x) (. j :r-foot :y))
  (col hood)
  (node nx (+ ny 1.0) 1.2)
  (node nx (+ ny 3.0) 1.2)
  (col pal.cobalt)
  (node (+ nx 1.0) (+ ny 5.0) 0.9)
  (when (> flow 40.0)
    (col-a pal.cobalt (* 0.5 (- 1.0 (/ flow 200.0))))
    (node nx ny (+ 5.0 (* (sin (* (love.timer.getTime) 10.0)) 1.2))))
  (head hx hy st ph headband-color)
  (when (= st "freeze")
    (sweat hx hy ph))))

(fn crowd [opts]
  (let [phase (or (and opts opts.phase) 0.0)
        roar (or (and opts opts.roar) 0.0)
        app (or (and opts opts.app) 0.0)
        miss (or (and opts opts.miss) 0.0)
        hype (or (and opts opts.hype) 0.0)
        t (love.timer.getTime)]
    (for [i 1 15]
      (let [x (+ 17.0 (* (- i 1) 8.4))
            pop (let [ps (sin (* phase 2.0 math.pi))]
                  (* ps ps))
            bob (* (sin (+ (* t 2.0) (* i 1.3))) 1.2)
            jump (if (> app 0.0) (* app 4.0) 0.0)
            slump (if (> miss 0.0) (* miss 2.5) 0.0)
            y (- (+ 26.0 bob jump slump) (* pop 1.5))
            arm (or (> roar 0.0) (> hype 55.0))]
        (when (and arm (= (% i 3) 0))
          (col pal.ink)
          (love.graphics.setLineWidth 1.0)
          (love.graphics.line x (- y 4.0) x (- y 1.0)))
        (col (if (> roar 0.0) pal.active pal.muted))
        (node x y 2.2)))))

{:draw draw :crowd crowd}
