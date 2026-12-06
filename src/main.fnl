(import-macros {: when-dev : traceback} :build)

(local error (require :error))

(local context {})

(fn context.switch [mode ...]
  (set context.mode-name mode)
  (set context.mode (require mode))
  (set context.state (context.mode.init ...)))

(fn love.load [_args]
  (love.graphics.setDefaultFilter "nearest" "nearest")
  (context.switch :start))

(fn handle-callback-result [ok ...]
  (if ok
      (case ... mode_ (context.switch ...))
      (case ... fatal (error fatal 0))))

(fn call-mode-callback [event args]
  (case (. context.mode event)
    f (handle-callback-result (xpcall #(f context.state args)
                                      #(when (not= context.mode-name :error)
                                         (context.switch :error
                                                         context.mode-name $
                                                         (traceback)))))))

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
