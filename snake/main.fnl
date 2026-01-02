;; game functions
(global G {:tick 0 :frametime 0.25})
(global player {})

(fn G.new_berry [self]
  (fn check_berry [berry playertiles]
    (var return false)
    (each [idx val (ipairs playertiles) &until return]
      (set return (and (= val.x berry.x) (= val.y berry.y))))
    return)
  (fn gen_berry []
    {:x (math.random 0 31) :y (math.random 0 31)})
  (var berry (gen_berry))
  (while (check_berry berry player.tiles)
    (set berry (gen_berry)))
  (set self.berry berry))

(fn G.draw [self]
  (love.graphics.setColor (love.math.colorFromBytes 101 181 245))
  (love.graphics.rectangle :fill (* self.berry.x 20) (* self.berry.y 20) 20 20))

(fn G.gameover [self]
  (love.event.quit))

;; player functions

(fn player.init [self]
  (set self.tiles [{:x 16 :y 16} {:x 15 :y 16} {:x 14 :y 16}])
  (set self.dir :right)
  (set self.moved? false)
  (set self.grow 0))

(fn player.checkwalls [self] ; returns a boolean
  (let [x (. self.tiles 1 :x) y (. self.tiles 1 :y)]
    (or (> x 31) (< x 0) (> y 31) (< y 0))))

(fn player.checkberry [self] ; returns a boolean
  (and (= (. self.tiles 1 :x) G.berry.x) (= (. self.tiles 1 :y) G.berry.y)))

(fn player.checkself [self] ; returns a boolean
  (let [x (. self.tiles 1 :x) y (. self.tiles 1 :y)]
    (var return false)
    (each [idx val (ipairs self.tiles) &until return]
      (when (> idx 1)
        (set return (and (= x val.x) (= y val.y)))))
    return))

(fn player.draw [self]
  (love.graphics.setColor (love.math.colorFromBytes 255 235 61))
  (each [idx val (ipairs self.tiles)]
    (love.graphics.rectangle :fill (* val.x 20) (* val.y 20) 20 20)))

(fn player.update [self]
  (if (> self.grow 0)
    (set self.grow (- self.grow 1))
    (table.remove self.tiles))
  (table.insert self.tiles 1 (case self.dir 
                               :up    {:x (. self.tiles 1 :x) :y (- (. self.tiles 1 :y) 1)}
                               :down  {:x (. self.tiles 1 :x) :y (+ (. self.tiles 1 :y) 1)}
                               :right {:x (+ (. self.tiles 1 :x) 1) :y (. self.tiles 1 :y)}
                               :left  {:x (- (. self.tiles 1 :x) 1) :y (. self.tiles 1 :y)}))
  (if self.nextdir
    (do
      (set self.dir self.nextdir)
      (set self.nextdir nil))
    (set self.moved? false))
  (when (self:checkberry)
    (G:new_berry)
    (set self.grow (+ self.grow 1)))
  (when (or (self:checkwalls) (self:checkself))
    (G:gameover)))

;; love callbacks

(fn love.load []
  (love.window.setMode 640 640)
  (love.graphics.setBackgroundColor 0 0 0)
  (player:init)
  (G:new_berry))

(fn love.draw []
  ; (love.graphics.clear 0 0 0)
  (G:draw)
  (player:draw))

(fn love.update [dt]
  (set G.tick (+ G.tick dt))
  (when (>= G.tick G.frametime)
        (set G.tick 0)
        (player:update)))

(fn love.keypressed [key scancode isrepeat]
  (local dir (case key
               (where (or :left  :a) (not (= player.dir :right))) :left
               (where (or :right :d) (not (= player.dir :left))) :right
               (where (or :up    :w) (not (= player.dir :down))) :up
               (where (or :down  :s) (not (= player.dir :up))) :down
               _ nil))
  (when dir
      (if (not player.moved?)
          (do
            (set player.moved? true)
            (set player.dir dir))
          (set player.nextdir dir)))
  (case key
    :escape (love.event.quit)))
