
(global colors [[(love.math.colorFromBytes 255 255 255)]
                [(love.math.colorFromBytes 0   0   255)]
                [(love.math.colorFromBytes 0   255 0)]
                [(love.math.colorFromBytes 255 255 0)]
                [(love.math.colorFromBytes 255 0   0)]
                [(love.math.colorFromBytes 255 0   255)]
                [(love.math.colorFromBytes 0   255 255)]
                [(love.math.colorFromBytes 0   255 255)]
                [(love.math.colorFromBytes 0   255 255)]
                [(love.math.colorFromBytes 0   255 255)]])

(global game {})


(fn gen-map [sizex sizey minecount]
  (fn new-mine []
    {:x (math.random 1 sizex) :y (math.random 1 sizey)})
  (fn check-surroundings [x y minefield]
    (fn is-mine [x y]
      (if (= (?. minefield x y) -1)
          1
          0))
    (+
      (is-mine (- x 1) (- y 1))
      (is-mine x       (- y 1))
      (is-mine (+ x 1) (- y 1))
      (is-mine (- x 1) y)
      (is-mine (+ x 1) y)
      (is-mine (- x 1) (+ y 1))
      (is-mine x       (+ y 1))
      (is-mine (+ x 1) (+ y 1))))
  (local out [])
  (for [x 1 sizex]
    (tset out x [])
    (for [y 1 sizey]
      (tset out x y 0)))
  (var mines 0)
  (while (< mines minecount)
    (local mine (new-mine))
    (when (not= (. out mine.x mine.y) -1)
      (tset out mine.x mine.y -1)
      (set mines (+ mines 1))))
  (each [x column (ipairs out)]
    (each [y val (ipairs column)]
      (when (not= val -1)
        (tset out x y (check-surroundings x y out)))))
  out)


(fn game.draw-map [self]
  (each [x col (ipairs self.map)]
    (each [y val (ipairs col)]
      (if
        (= (?. self.state x y) 1)
        (do
          (love.graphics.setColor (love.math.colorFromBytes 200 200 200))
          (love.graphics.rectangle :fill (* (- x 1) 40) (* (- y 1) 40) 40 40)
          (when (= val -1)
            (love.graphics.setColor 1.0 1.0 1.0 nil)
            (love.graphics.rectangle :fill (* (- x 1) 40) (* (- y 1) 40) 40 40))
          (when (> val 0)
            (love.graphics.setColor (. colors val))
            (love.graphics.print val (* (- x 1) 40) (* (- y 1) 40) 0 4 4 0 2)))
        (= (?. self.state x y) 0)
        (do
          (love.graphics.setColor (love.math.colorFromBytes 0   0   0))
          (love.graphics.rectangle :fill (* (- x 1) 40) (* (- y 1) 40) 40 40)
          (love.graphics.setColor (love.math.colorFromBytes 100 100 100))
          (love.graphics.rectangle :line (* (- x 1) 40) (* (- y 1) 40) 40 40))
        (= (?. self.state x y) 2)
        (do
          (love.graphics.setColor 1.0 0.0 0.0 nil)
          (love.graphics.rectangle :fill (* (- x 1) 40) (* (- y 1) 40) 40 40))))))

(fn game.reveal [self x y]
  (if (= (?. self.state x y) 0)
      (do
        (tset self.state x y 1)
        (if (= (. self.map x y) -1)
            (game:game-over)
            (= (. self.map x y) 0)
            (do 
              (self:reveal (- x 1) (- y 1))
              (self:reveal (- x 1)    y)
              (self:reveal (- x 1) (+ y 1))
              (self:reveal    x    (- y 1))
              (self:reveal    x    (+ y 1))
              (self:reveal (+ x 1) (- y 1))
              (self:reveal (+ x 1)    y)
              (self:reveal (+ x 1) (+ y 1)))))
      (= self.game-state :first-pcik)))

(fn game.flag [self x y]
  (if (= (?. self.state x y) 0)
      (tset self.state x y 2)
      (= (?. self.state x y) 2)
      (tset self.state x y 0)))

(fn game.game-over [self]
  (each [x col (ipairs self.map)]
    (each [y val (ipairs col)]
      (when (= val -1)
        (tset self.state x y 1))))
  (set self.wait-for-continue true))

(fn game.new-game [self]
  (set self.map (gen-map 9 9 10))
  (set self.state (do
                     (local out [])
                     (for [x 1 9]
                       (tset out x [])
                       (for [y 1 9]
                         (tset out x y 0)))
                     out))
  (set self.game-state :first-pick))

(fn game.continue [self]
  (when (= self.game-state :wait-for-continue)
    (self:new-game)))

(fn love.load []
  (love.window.setMode 360 360)
  (game:new-game))

(fn love.draw []
  (game:draw-map))

(fn love.keypressed [key]
  (case key
    :escape (love.event.quit)
    :r (game:new-game)
    _ (game:continue)))

(fn love.mousepressed [x y button]
  (let [x (+ (// x 40) 1)
        y (+ (// y 40) 1)]
    (case button
      1 (game:reveal x y)
      2 (game:flag x y))))
