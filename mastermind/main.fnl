
;; game object

(global game {})
(set game.colors [:red :blue :green :white :yellow :black])

(fn game.get_color [color]
  (case color
    :red [1 0 0]
    :blue [0 0 1]
    :green [0 1 0]
    :white [1 1 1]
    :yellow [1 1 0]
    :black [0 0 0]
    :border [0.5 0.5 0.5]))

(fn game.init [self]
  (set self.color_selected :red)
  (set self.key [])
  (self:reset))

(fn game.reset [self]
  (for [i 1 4]
    (tset self.key i (. game.colors (math.random 1 (length game.colors)))))
  (set self.board [])
  (set self.results [])
  (set self.guess [])
  (set self.guesses 0)
  (set self.revealed true)
  (set self.status :playing))

(fn game.submit [self]
  (fn check_guess []
    (fn copy [tbl]
      (let [out []]
        (each [idx val (ipairs tbl)]
          (tset out idx val))
        out))
    (let [out [] guess (copy self.guess) guess2 (copy self.guess) key (copy self.key) key2 (copy self.key)]
      (var removed 0)
      (each [idx val (ipairs key)]
        (when (= val (. guess idx))
          (table.insert out :green)
          (table.remove guess2 (- idx removed))
          (table.remove key2 (- idx removed))
          (set removed (+ removed 1))))
      (when (= removed 4)
          (set self.status :win)
          (set self.revealed true))
      (each [idx val (ipairs key2)]
        (each [gidx gval (ipairs guess2)]
          (when (= val gval)
            (table.insert out :yellow)
            (lua :break))))
      (for [i (+ (length out) 1) 4]
        (table.insert out :border))
      out))
  (when (= (do (var out 0) (for [i 1 4] (if (. self.guess i) (set out (+ out 1)))) out) 4)
    (set self.guesses (+ self.guesses 1))
    (tset self.board self.guesses self.guess)
    (tset self.results self.guesses (check_guess))
    (set self.guess [])
    (if (and (>= self.guesses 10) (not (= self.status :win)))
        (set self.status :lose))))


;; love callbacks

(fn love.load []
  (love.window.setMode 280 440)
  (love.graphics.setBackgroundColor (love.math.colorFromBytes 160 160 160))
  (game:init))

(fn love.draw []
  ;; draw colors
  (each [idx val (ipairs game.colors)]
    (love.graphics.setColor (game.get_color val))
    (love.graphics.rectangle :fill (+ 220 (* (% idx 3) 20)) (+ 360 (* (// (- idx 1) 3) 20)) 20 20))
  (love.graphics.setColor (game.get_color game.color_selected))
  (love.graphics.rectangle :fill 220 310 60 40)
  ;; draw previous guesses
  (for [i 1 game.guesses]
    (local y (- 440 (* i  40)))
    (each [idx val (ipairs (. game.board i))]
      (love.graphics.setColor (game.get_color val))
      (love.graphics.rectangle :fill (* (- idx 1) 40) y 40 40))
    (each [idx val (ipairs (. game.results i))]
      (love.graphics.setColor (game.get_color val))
      (love.graphics.rectangle :fill (+ 170 (* (% idx 2) 20)) (+ y (* (// (- idx 1) 2) 20)) 20 20)))
  ;; draw current guess
  (local y (- 440 (* (+ game.guesses 1) 40)))
  (for [i 1 4]
    (local x (* (- i 1) 40))
    (when (. game.guess i)
      (love.graphics.setColor (game.get_color (. game.guess i)))
      (love.graphics.rectangle :fill x y 40 40))
    (love.graphics.setColor (game.get_color :border))
    (love.graphics.rectangle :line x y 40 40))
  ;; draw key
  (when game.revealed 
    (each [idx val (ipairs game.key)]
      (love.graphics.setColor (game.get_color val))
      (love.graphics.rectangle :fill (* (- idx 1) 40) 0 40 40)))
  ;; draw submit button
  (love.graphics.setColor 0 1 0)
  (love.graphics.rectangle :fill 220 240 60 40)
  (love.graphics.setColor 1 1 1)
  (love.graphics.print :Submit! 225 250))

(fn love.mousereleased [x y button istouch presses]
  (if (or (= game.status :win) (= game.status :lose))
      (game:reset)
      (set game.color_selected
           (let [x (// (- x 200) 20) y (// (- y 340) 20)]
             (case [x y]
               [1 1] :green
               [2 1] :red
               [3 1] :blue
               [1 2] :black
               [2 2] :white
               [3 2] :yellow
               _ game.color_selected)))
      (when (and (>= y (- 440 (* (+ game.guesses 1) 40))) (< y (- 440 (* 40 game.guesses))) (< x 160))
        (tset game.guess (+ (// x 40) 1) game.color_selected))
      (when (and (>= y 240) (< y 280) (>= x 220) (< x 280))
        (game:submit))))

(fn love.keypressed [key]
  (if (= key :escape)
      (love.event.quit)
      (= key :o)
      (game:submit)
      (= key :r)
      (game:reset)
      (= key :p)
      (print (table.concat game.key " "))))
