;; Start screen

(local palette (require :palette))

(local font (love.graphics.newFont "assets/Kenney Future Square.ttf" 48))

(local blink-interval .4)

(fn init []
  (love.graphics.setFont font)
  (love.graphics.setBackgroundColor palette.cyan)
  (love.graphics.setColor palette.black)
  {:blink true :blink-timer 0})

(fn draw [state]
  (when state.blink
    (love.graphics.printf "Press A to start" 220 140 200 "center")))

(fn update [state dt]
  (set state.blink-timer (+ state.blink-timer dt))
  (when (<= blink-interval state.blink-timer)
    (set state.blink-timer 0)
    (set state.blink (not state.blink))))

(fn gamepadpressed [_state _joystick button]
  (case button
    :a :game))

{: init : draw : update : gamepadpressed}
