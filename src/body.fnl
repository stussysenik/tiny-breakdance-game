(local pal (require :src.palette))

(fn col [c] (love.graphics.setColor (unpack c)))
(fn col-a [c a] (love.graphics.setColor (. c 1) (. c 2) (. c 3) a))

(fn seg [x1 y1 x2 y2 w]
  (love.graphics.setLineWidth w)
  (love.graphics.line x1 y1 x2 y2))

(fn node [x y r] (love.graphics.circle "fill" x y r))

(fn shoe [x y]
  (col pal.paper)
  (love.graphics.rectangle "fill" (- x 2.0) (- y 1.2) 4.0 2.4)
  (col pal.terra)
  (love.graphics.rectangle "fill" (- x 2.0) (- y 0.4) 4.0 1.2)
  (col pal.ink)
  (love.graphics.setLineWidth 1.0)
  (love.graphics.rectangle "line" (- x 2.0) (- y 1.2) 4.0 2.4))

(fn trail [ts]
  (let [n (length ts)]
    (each [i t (ipairs ts)]
      (col-a pal.cobalt (* 0.45 (/ i n)))
      (love.graphics.circle "fill" t.x t.y (* 1.2 (- 1.2 (* 0.6 (/ i n))))))))

(fn draw [j opts]
  (let [flow (or (and opts opts.flow) 0.0)
        ts (or (and opts opts.trail) [])
        hx (. j :head :x)
        hy (. j :head :y)
        nx (. j :neck :x)
        ny (. j :neck :y)]
    (trail ts)
    (col pal.card)
    (seg 13 32 (. j :hips :x) (. j :hips :y) 1.0)
    (seg 141 32 (. j :hips :x) (. j :hips :y) 1.0)
    (col pal.card)
    (love.graphics.rectangle "fill" 28 95 98 7)
    (col pal.ink)
    (love.graphics.rectangle "line" 28 95 98 7)
    (col pal.ink)
    (seg (. j :hips :x) (. j :hips :y) nx ny 2.0)
    (when (> flow 40.0)
      (col-a pal.cobalt (* 0.45 (- 1.0 (/ flow 200.0))))
      (love.graphics.circle "fill" nx ny (+ 4.0 (* (math.sin (* (love.timer.getTime) 10.0)) 1.0))))
    (col pal.active)
    (node (+ nx 2.0) (+ ny 3.5) 1.0)
    (node (+ nx 3.0) (+ ny 6.0) 0.9)
    (col pal.ink)
    (love.graphics.circle "fill" hx hy 3.5)
    (col pal.active)
    (love.graphics.rectangle "fill" (- hx 3.5) (- hy 2.2) 7.0 1.6)
    (love.graphics.rectangle "fill" (+ hx 3.0) (- hy 1.0) 1.6 3.0)
    (col pal.ink)
    (love.graphics.setLineWidth 1.0)
    (love.graphics.circle "line" hx hy 3.5)
    (seg (. j :l-shoulder :x) (. j :l-shoulder :y) (. j :l-elbow :x) (. j :l-elbow :y) 1.0)
    (seg (. j :l-elbow :x) (. j :l-elbow :y) (. j :l-hand :x) (. j :l-hand :y) 1.0)
    (seg (. j :r-shoulder :x) (. j :r-shoulder :y) (. j :r-elbow :x) (. j :r-elbow :y) 1.0)
    (seg (. j :r-elbow :x) (. j :r-elbow :y) (. j :r-hand :x) (. j :r-hand :y) 1.0)
    (seg (. j :l-hip :x) (. j :l-hip :y) (. j :l-knee :x) (. j :l-knee :y) 2.0)
    (seg (. j :l-knee :x) (. j :l-knee :y) (. j :l-foot :x) (. j :l-foot :y) 2.0)
    (seg (. j :r-hip :x) (. j :r-hip :y) (. j :r-knee :x) (. j :r-knee :y) 2.0)
    (seg (. j :r-knee :x) (. j :r-knee :y) (. j :r-foot :x) (. j :r-foot :y) 2.0)
    (node (. j :l-hand :x) (. j :l-hand :y) 1.2)
    (node (. j :r-hand :x) (. j :r-hand :y) 1.2)
    (shoe (. j :l-foot :x) (. j :l-foot :y))
    (shoe (. j :r-foot :x) (. j :r-foot :y))))

(fn crowd [opts]
  (let [phase (or (and opts opts.phase) 0.0)
        roar (or (and opts opts.roar) 0.0)
        app (or (and opts opts.app) 0.0)
        miss (or (and opts opts.miss) 0.0)
        hype (or (and opts opts.hype) 0.0)
        t (love.timer.getTime)]
    (for [i 1 15]
      (let [x (+ 17.0 (* (- i 1) 8.4))
            pop (let [ps (math.sin (* phase 2.0 math.pi))]
                  (* ps ps))
            bob (* (math.sin (+ (* t 2.0) (* i 1.3))) 1.2)
            jump (if (> app 0.0) (* app 4.0) 0.0)
            slump (if (> miss 0.0) (* miss 2.5) 0.0)
            y (- (+ 26.0 bob jump slump) (* pop 1.5))
            arm (or (> roar 0.0) (> hype 55.0))]
        (when (and arm (= (% i 3) 0))
          (col pal.ink)
          (love.graphics.setLineWidth 1.0)
          (love.graphics.line x (- y 4.0) x (- y 1.0)))
        (col (if (> roar 0.0) pal.active pal.muted))
        (love.graphics.circle "fill" x y 2.0)))))

{:draw draw :crowd crowd}
