(local {:min min :max max :abs abs :sin sin :cos cos} math)
(local L-TORSO 16.0)
(local L-HEAD 6.0)
(local L-LIMB 10.0)
(local HALF-PI (/ math.pi 2.0))

(fn rad [deg] (* deg (/ math.pi 180.0)))
(fn joint [name x y] {:name name :x x :y y})

(fn new []
  {:state "idle"
   :velocity 0.0
   :torso-angle -90.0
   :balance 100.0
   :phase 0.0
   :x 77.0
   :hips {:x 77.0 :y 70.0}
   :dt (/ 1 60)
   :pose nil
   :lean-time 0.0
   :dir 0})

(fn update [b dt target z? x? dir difficulty-mult]
  (local x (or b.x 77.0))
  (local b {:state b.state
            :velocity b.velocity
            :torso-angle b.torso-angle
            :balance b.balance
            :phase b.phase
            :pose b.pose
            :x x
            :hips {:x b.hips.x :y b.hips.y}
            :lean-time (or b.lean-time 0.0)
            :dir dir})
  (local dm (or difficulty-mult 1.0))
  (set b.dt dt)
  (set b.phase (+ b.phase dt))
  (when (not= b.state "crash")
    ;; Over-leaning check
    (let [is-active (not= b.state "idle")]
      (if (and is-active (not= dir 0))
          (set b.lean-time (+ b.lean-time dt))
          (set b.lean-time (max 0.0 (- b.lean-time (* dt 2.0)))))
      (if (and is-active (> b.lean-time 1.0))
          (do (set b.state "crash")
              (set b.velocity 0.0)
              (set b.balance 0.0))
          ;; Normal state transitions with constraints
          (let [in-power? (fn [s] (or (= s "windmill") (= s "flare") (= s "headspin")))
                current b.state]
            (if (and x? (not= current "freeze"))
                (if (and (in-power? current) (> b.velocity 180.0))
                    (do (set b.state "crash")
                        (set b.velocity 0.0)
                        (set b.balance 0.0))
                    (do (set b.state "freeze")
                        (set b.velocity (* b.velocity 0.3))))
                (and (not x?) (= current "freeze"))
                (set b.state "idle")
                (and (not= current "freeze") (not= current target))
                (if (and (in-power? current) (in-power? target) (< b.balance 40.0))
                    (do (set b.state "crash")
                        (set b.velocity 0.0)
                        (set b.balance 0.0))
                    (set b.state target)))))))
  (match b.state
    "idle"
    (do (set b.hips {:x x :y (+ 75.0 (* (sin (* b.phase 4.0)) 1.5))})
        (set b.torso-angle (+ -90.0 (* (sin (* b.phase 2.0)) 2.0)))
        (set b.velocity 0.0)
        (set b.balance (min 100.0 (+ b.balance (* dt 50.0)))))
    "windmill"
    (do (if z? (set b.velocity (+ b.velocity (* 350.0 dt)))
             (set b.velocity (- b.velocity (* 80.0 dt))))
        (set b.velocity (min 600.0 (max 80.0 b.velocity)))
        (set b.torso-angle (+ b.torso-angle (* b.velocity dt)))
        (let [r (rad b.torso-angle)]
          (set b.hips {:x (+ x (* (sin r) 10.0))
                       :y (+ 88.0 (* (abs (cos r)) 6.0))})
          (if (not= dir 0)
              (set b.balance (+ b.balance (* dt 30.0)))
              (set b.balance (- b.balance (* (abs (sin r)) 10.0 dt dm))))
          (set b.balance (min 100.0 b.balance))
          (when (<= b.balance 0.0)
            (set b.balance 0.0)
            (set b.state "crash")
            (set b.velocity 0.0))))
    "flare"
    (do (if z? (set b.velocity (+ b.velocity (* 280.0 dt)))
             (set b.velocity (- b.velocity (* 60.0 dt))))
        (set b.velocity (min 450.0 (max 100.0 b.velocity)))
        (set b.torso-angle (+ b.torso-angle (* b.velocity dt)))
        (let [r (rad b.torso-angle)]
          (set b.hips {:x (+ x (* (cos r) 16.0))
                       :y (+ 76.0 (* (sin r) 8.0))})
          (set b.balance (- b.balance (* dt 7.0 dm)))
          (when (not= dir 0)
            (set b.balance (min 100.0 (+ b.balance (* dt 25.0)))))
          (when (<= b.balance 0.0)
            (set b.balance 0.0)
            (set b.state "crash")
            (set b.velocity 0.0))))
    "headspin"
    (do (if z? (set b.velocity (+ b.velocity (* 400.0 dt)))
             (set b.velocity (- b.velocity (* 100.0 dt))))
        (set b.velocity (min 800.0 (max 150.0 b.velocity)))
        (set b.torso-angle (+ b.torso-angle (* b.velocity dt)))
        (set b.hips {:x (+ x (* (sin (* b.phase 10.0)) (- 1.0 (/ b.balance 100.0)) 8.0))
                     :y 66.0})
        (set b.balance (- b.balance (* dt 14.0 dm)))
        (when (not= dir 0)
          (set b.balance (min 100.0 (+ b.balance (* dt 45.0)))))
        (when (<= b.balance 0.0)
          (set b.balance 0.0)
          (set b.state "crash")
          (set b.velocity 0.0)))
    "freeze"
    (do (set b.velocity (max 0.0 (- b.velocity (* 400.0 dt))))
        (set b.hips {:x x :y 80.0})
        (set b.torso-angle -135.0)
        (if (= dir 0)
            (set b.balance (- b.balance (* dt 20.0 dm)))
            (set b.balance (min 100.0 (+ b.balance (* dt 50.0)))))
        (when (<= b.balance 0.0)
          (set b.balance 0.0)
          (set b.state "crash")
          (set b.velocity 0.0)))
    "crash"
    (do (set b.hips {:x b.hips.x :y (min 95.0 (+ b.hips.y (* dt 120.0)))})
        (set b.torso-angle (+ (* b.torso-angle 0.95) 0.5))
        (set b.velocity 0.0)
        (set b.balance 0.0)))
  b)

(fn idle-limbs [c]
  (let [lex (+ c.lsx 3.0) ley (+ c.lsy 6.0)
        rex (- c.rsx 3.0) rey (+ c.rsy 6.0)
        lkx (+ c.lhx 1.0) lky (+ c.lhy 8.0)
        rkx (- c.rhx 1.0) rky (+ c.rhy 8.0)]
    {:l-elbow [lex ley] :l-hand [(+ lex 1.0) (+ ley 5.0)]
     :r-elbow [rex rey] :r-hand [(- rex 1.0) (+ rey 5.0)]
     :l-knee [lkx lky] :l-foot [lkx 95.0]
     :r-knee [rkx rky] :r-foot [rkx 95.0]}))

(fn mill-limbs [c]
  (let [leg-l (+ c.r math.pi -0.7)
        leg-r (+ c.r math.pi 0.7)
        lkx (+ c.lhx (* (cos leg-l) 8.0)) lky (+ c.lhy (* (sin leg-l) 8.0))
        rkx (+ c.rhx (* (cos leg-r) 8.0)) rky (+ c.rhy (* (sin leg-r) 8.0))
        lex (+ c.lsx (* (cos (- c.r 0.5)) 5.0)) ley (+ c.lsy (* (sin (- c.r 0.5)) 5.0))
        rex (+ c.rsx (* (cos (+ c.r 0.5)) 5.0)) rey (+ c.rsy (* (sin (+ c.r 0.5)) 5.0))]
    {:l-elbow [lex ley]
     :l-hand [(+ lex (* (cos (+ c.r 0.5)) 4.0)) (+ ley (* (sin (+ c.r 0.5)) 4.0))]
     :r-elbow [rex rey]
     :r-hand [(+ rex (* (cos (- c.r 0.5)) 4.0)) (+ rey (* (sin (- c.r 0.5)) 4.0))]
     :l-knee [lkx lky]
     :l-foot [(+ lkx (* (cos leg-l) 8.0)) (+ lky (* (sin leg-l) 8.0))]
     :r-knee [rkx rky]
     :r-foot [(+ rkx (* (cos leg-r) 8.0)) (+ rky (* (sin leg-r) 8.0))]}))

(fn flare-limbs [c]
  (let [leg-ph (* c.phase 5.0)
        leg-l (+ c.r math.pi (* (sin leg-ph) 0.8))
        leg-r (+ c.r math.pi (* (cos leg-ph) 0.8))
        lkx (+ c.lhx (* (cos leg-l) L-LIMB)) lky (+ c.lhy (* (sin leg-l) L-LIMB))
        rkx (+ c.rhx (* (cos leg-r) L-LIMB)) rky (+ c.rhy (* (sin leg-r) L-LIMB))
        lfx (+ lkx (* (cos (+ leg-l 0.3)) L-LIMB)) lfy (+ lky (* (sin (+ leg-l 0.3)) L-LIMB))
        rfx (+ rkx (* (cos (- leg-r 0.3)) L-LIMB)) rfy (+ rky (* (sin (- leg-r 0.3)) L-LIMB))
        lhx (- c.lsx 3.0) rhx (+ c.rsx 3.0)
        arms (if (> (cos leg-ph) 0)
                {:l-elbow [(- (/ (+ c.lsx lhx) 2.0) 2.0) (/ (+ c.lsy 95.0) 2.0)]
                 :l-hand [lhx 95.0]
                 :r-elbow [rhx (- c.rsy 3.0)]
                 :r-hand [(+ rhx 3.0) (- c.rsy 5.0)]}
                {:r-elbow [(+ (/ (+ c.rsx rhx) 2.0) 2.0) (/ (+ c.rsy 95.0) 2.0)]
                 :r-hand [rhx 95.0]
                 :l-elbow [(- c.lsx 3.0) (- c.lsy 3.0)]
                 :l-hand [(- c.lsx 6.0) (- c.lsy 5.0)]})]
    {:l-elbow (. arms :l-elbow) :l-hand (. arms :l-hand)
     :r-elbow (. arms :r-elbow) :r-hand (. arms :r-hand)
     :l-knee [lkx lky] :l-foot [lfx lfy]
     :r-knee [rkx rky] :r-foot [rfx rfy]}))

(fn spin-limbs [c]
  (let [leg-l (- c.r 0.6)
        leg-r (+ c.r 0.6)
        lkx (+ c.lhx (* (cos leg-l) L-LIMB)) lky (+ c.lhy (* (sin leg-l) L-LIMB))
        rkx (+ c.rhx (* (cos leg-r) L-LIMB)) rky (+ c.rhy (* (sin leg-r) L-LIMB))
        lex (+ c.lsx (* (cos (+ c.r 1.2)) 6.0)) ley (+ c.lsy (* (sin (+ c.r 1.2)) 6.0))
        rex (+ c.rsx (* (cos (- c.r 1.2)) 6.0)) rey (+ c.rsy (* (sin (- c.r 1.2)) 6.0))]
    {:l-elbow [lex ley]
     :l-hand [(+ lex (* (cos (+ c.r 0.6)) 5.0)) (+ ley (* (sin (+ c.r 0.6)) 5.0))]
     :r-elbow [rex rey]
     :r-hand [(+ rex (* (cos (- c.r 0.6)) 5.0)) (+ rey (* (sin (- c.r 0.6)) 5.0))]
     :l-knee [lkx lky]
     :l-foot [(+ lkx (* (cos leg-l) L-LIMB)) (+ lky (* (sin leg-l) L-LIMB))]
     :r-knee [rkx rky]
     :r-foot [(+ rkx (* (cos leg-r) L-LIMB)) (+ rky (* (sin leg-r) L-LIMB))]}))

(fn freeze-limbs [c]
  (let [leg-l (+ c.r math.pi -0.4)
        leg-r (+ c.r math.pi 0.8)
        lhx (- c.lhx 8.0)
        lkx (+ c.lhx (* (cos leg-l) 8.0)) lky (+ c.lhy (* (sin leg-l) 8.0))
        rkx (+ c.rhx (* (cos leg-r) 8.0)) rky (+ c.rhy (* (sin leg-r) 8.0))
        rex (+ c.rsx 4.0) rey (- c.rsy 6.0)]
    {:l-elbow [(- lhx 3.0) (/ (+ c.lsy 95.0) 2.0)]
     :l-hand [lhx 95.0]
     :r-elbow [rex rey]
     :r-hand [(+ rex 3.0) (+ rey 4.0)]
     :l-knee [lkx lky]
     :l-foot [(+ lkx (* (cos (+ leg-l 1.2)) 6.0)) (+ lky (* (sin (+ leg-l 1.2)) 6.0))]
     :r-knee [rkx rky]
     :r-foot [(+ rkx (* (cos (- leg-r 1.0)) 6.0)) (+ rky (* (sin (- leg-r 1.0)) 6.0))]}))

(fn crash-limbs [c]
  (let [lhx (- c.lsx 5.0) rhx (+ c.rsx 5.0)
        lfx (- c.lhx 8.0) rfx (+ c.rhx 8.0)]
    {:l-elbow [(/ (+ c.lsx lhx) 2.0) 92.0]
     :l-hand [lhx 95.0]
     :r-elbow [(/ (+ c.rsx rhx) 2.0) 92.0]
     :r-hand [rhx 95.0]
     :l-knee [(/ (+ c.lhx lfx) 2.0) 94.0]
     :l-foot [lfx 95.0]
     :r-knee [(/ (+ c.rhx rfx) 2.0) 94.0]
     :r-foot [rfx 95.0]}))

(fn copy-out [out]
  (collect [k j (pairs out)]
    (values k (joint j.name j.x j.y))))

(fn blend [b out]
  (let [pose (or b.pose (copy-out out))
        k (math.min 1.0 (* 8.0 (or b.dt (/ 1 60))))]
    (set b.pose pose)
    (each [name target (pairs out)]
      (let [p (. pose name)]
        (set p.x (+ p.x (* (- target.x p.x) k)))
        (set p.y (+ p.y (* (- target.y p.y) k)))))
    pose))

(fn joints [b]
  (let [x (or b.x 77.0)
        visual-angle (+ b.torso-angle (* (or b.dir 0) 8.0))
        r (rad visual-angle)
        cr (cos r) sr (sin r)
        so (+ r HALF-PI)
        spn (= b.state "headspin")
        hx (if spn (- x (* cr (+ L-HEAD L-TORSO))) b.hips.x)
        hy (if spn (- 95.0 (* sr (+ L-HEAD L-TORSO))) b.hips.y)
        nx (if spn (- x (* cr L-HEAD)) (+ hx (* cr L-TORSO)))
        ny (if spn (- 95.0 (* sr L-HEAD)) (+ hy (* sr L-TORSO)))
        hdx (if spn x (+ nx (* cr L-HEAD)))
        hdy (if spn 95.0 (+ ny (* sr L-HEAD)))
        lsx (+ nx (* (cos so) 4.0)) lsy (+ ny (* (sin so) 4.0))
        rsx (- nx (* (cos so) 4.0)) rsy (- ny (* (sin so) 4.0))
        lhx (+ hx (* (cos so) 3.0)) lhy (+ hy (* (sin so) 3.0))
        rhx (- hx (* (cos so) 3.0)) rhy (- hy (* (sin so) 3.0))
        ctx {:r r :phase b.phase
             :lsx lsx :lsy lsy :rsx rsx :rsy rsy
             :lhx lhx :lhy lhy :rhx rhx :rhy rhy}
        lim (match b.state
              "idle" (idle-limbs ctx)
              "windmill" (mill-limbs ctx)
              "flare" (flare-limbs ctx)
              "headspin" (spin-limbs ctx)
              "freeze" (freeze-limbs ctx)
              _ (crash-limbs ctx))
        out {:hips (joint :hips hx hy)
             :neck (joint :neck nx ny)
             :head (joint :head hdx hdy)
             :l-shoulder (joint :l-shoulder lsx lsy)
             :r-shoulder (joint :r-shoulder rsx rsy)
             :l-hip (joint :l-hip lhx lhy)
             :r-hip (joint :r-hip rhx rhy)}]
    (each [_ k (ipairs [:l-elbow :l-hand :r-elbow :r-hand :l-knee :l-foot :r-knee :r-foot])]
      (let [limb (. lim k)]
        (tset out k (joint k (. limb 1) (. limb 2)))))
    (when (= b.state "crash")
      (tset out :head (joint :head out.head.x 94.0)))
    (blend b out)))

{:new new :update update :joints joints}
