;; Main game

(local palette (require :palette))

(local font (love.graphics.newFont "assets/Kenney_Future_Square.ttf" 24))

(local tiles (love.graphics.newSpriteBatch (love.graphics.newImage "assets/tiles.png")
                                           3))

(fn tile-quad [n]
  (love.graphics.newQuad (* n 32) 0 32 42 32 42))

(local tile-quads {:dark (tile-quad 0)
                   :light (tile-quad 1)
                   :selection (tile-quad 2)})

(fn init []
  (let [grid-size {:x 11 :y 11}
        grid (fcollect [q 1 grid-size.x]
               (fcollect [r 1 grid-size.y]
                 {: q : r :s (- (- q) r) :state :light}))]
    {: grid-size : grid}))

{: init}
