;; Error screen
;; Based on https://codeberg.org/alexjgriffith/min-love2d-fennel/src/commit/3ddc2747e7eb5127203b1198916483fadbdc2e43/error-mode.fnl

;; This mode has two purposes:
;; * Display the stack trace that caused the error.
;; * Allow the user to decide whether to retry after reloading or quit.
;;
;; Since we can't know which module needs to be reloaded, we rely on the user
;; doing a ,reload foo in the repl.

(local palette (require :palette))

(local text "Press escape to quit.
Press space to return to the previous mode.")

(local font (love.graphics.setNewFont 16))

(fn draw [state]
  (love.graphics.print text 15 10)
  (love.graphics.print state.message 10 60)
  (love.graphics.print state.traceback 15 125))

(fn keypressed [state {: key}]
  (case key
    :escape (love.event.quit)
    :space state.old-mode))

(fn color-message [message]
  ;; Convert compiler's ANSI escape codes to Löve-friendly codes.
  (case (message:match "(.*)\027%[7m(.*)\027%[0m(.*)")
    (pre selected post) [[1 1 1] pre [1 0.2 0.2] selected [1 1 1] post]
    _ message))

(fn init [{: old-mode : message : traceback}]
  (love.graphics.setFont font)
  (love.graphics.setBackgroundColor palette.dark-red)
  (love.graphics.setColor palette.white)
  (print message)
  (print traceback)
  {: old-mode :message (color-message message) : traceback})

(fn clean-utf8 [s]
  (table.concat (icollect [_ c (s:gmatch utf8.charpattern)] c)))

(fn make-text [message trace]
  (table.concat [(clean-utf8 message) trace] "\n"))

(fn copy-to-clipboard [s]
  (when love.system (love.system.setClipboardText s)))

(fn draw [text]
  (when (love.graphics.isActive)
    (love.graphics.clear palette.dark-red)
    (let [pos 70]
      (love.graphics.printf text pos pos (- (love.graphics.getWidth) pos))
      (love.graphics.present))))

(fn handler [message]
  (print-error message 3)
  (when (ensure-window)
    (reset-state)
    (let [text (make-text message (traceback))
          state {:default-message "Press Ctrl+C to to copy this error"
                 :message nil
                 :message-expiry nil}]
      (fn []
        (print "getting events")
        (love.event.pump)
        (let [action (accumulate [action nil event a (love.event.poll)
                                  &until action]
                       (do
                         (print event)
                         (case event
                           :quit :quit
                           :keypressed (case a
                                         :escape :quit
                                         (where [:a]
                                                (love.keyboard.isDown :lctrl
                                                                      :rctrl))
                                         :copy))))]
          (print action)
          (when (= action :copy)
            (print "COPY")
            (copy-to-clipboard text)
            (set state.message "Copied to clipboard.")
            (set state.message-expiry (+ (love.timer.getTime) 1)))
          (draw (.. text "\n\n"
                    (if (< (love.timer.getTime) (or state.message-expiry 0))
                        state.message
                        state.default-message)))
          (love.timer.sleep .1)
          (case action
            :quit 1
            _ nil))))))

{: handler}
; (local text "Press escape to quit.
; Press space to return to the previous mode.")

; (local font (love.graphics.setNewFont 16))

; (fn draw [state]
;   (love.graphics.print text 15 10)
;   (love.graphics.print state.message 10 60)
;   (love.graphics.print state.traceback 15 125))

; (fn keypressed [state {: key}]
;   (case key
;     :escape (love.event.quit)
;     :space state.old-mode))

; (fn color-message [message]
;   ;; Convert compiler's ANSI escape codes to Löve-friendly codes.
;   (case (message:match "(.*)\027%[7m(.*)\027%[0m(.*)")
;     (pre selected post) [[1 1 1] pre [1 0.2 0.2] selected [1 1 1] post]
;     _ message))

; (fn init [{: old-mode : message : traceback}]
;   (love.graphics.setFont font)
;   (love.graphics.setBackgroundColor palette.dark-red)
;   (love.graphics.setColor palette.white)
;   (print message)
;   (print traceback)
;   {: old-mode :message (color-message message) : traceback})
