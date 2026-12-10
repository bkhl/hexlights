(import-macros {: when-dev} :build)

(local crash (require :crash))

(local context {})

(fn context.switch [mode ...]
  (set context.mode-name mode)
  (set context.mode (require mode))
  (set context.state (context.mode.init ...)))

(fn love.load [_args]
  (love.graphics.setDefaultFilter "nearest" "nearest")
  (context.switch :start))

(fn call-mode-callback [event args]
  (case (. context.mode event)
    f (case (f context.state args)
        {: new-mode} (context.switch new-mode))))

(fn love.errorhandler [...]
  (crash.handler ...))

(fn love.draw []
  (call-mode-callback :draw))

(fn love.update [dt]
  (call-mode-callback :update {: dt}))

(fn love.keypressed [key code isrepeat]
  (when-dev ((. (require :dev) :keypressed) context key))
  (if (and (love.keyboard.isDown "lctrl" "rctrl" "capslock") (= key "q"))
      (love.event.quit)
      (not isrepeat)
      (call-mode-callback :keypressed {: key : code})))

(fn love.gamepadpressed [joystick button]
  (call-mode-callback :gamepadpressed {: joystick : button}))
