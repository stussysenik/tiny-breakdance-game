(local pal (require :src.palette))

(fn col [c] (love.graphics.setColor (unpack c)))

(fn seg [x1 y1 x2 y2 w]
  (love.graphics.setLineWidth w)
  (love.graphics.line x1 y1 x2 y2))

(fn node [x y r] (love.graphics.circle "fill" x y r))

(fn draw [j]
  (col pal.card)
  (seg 13 20 (. j :hips :x) (. j :hips :y) 1.0)
  (seg 141 20 (. j :hips :x) (. j :hips :y) 1.0)
  (col pal.card)
  (love.graphics.rectangle "fill" 28 95 98 7)
  (col pal.ink)
  (love.graphics.rectangle "line" 28 95 98 7)
  (col pal.ink)
  (seg (. j :hips :x) (. j :hips :y) (. j :neck :x) (. j :neck :y) 2.0)
  (love.graphics.circle "fill" (. j :head :x) (. j :head :y) 3.5)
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
  (node (. j :l-foot :x) (. j :l-foot :y) 1.5)
  (node (. j :r-foot :x) (. j :r-foot :y) 1.5))

{:draw draw}
