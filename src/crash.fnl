;; Error handler

(import-macros {: if-dev : traceback} :build)

(local palette (require :palette))
(local {: startswith} (require :util))

(local crash-source (. (debug.getinfo 1 "S") :source))

(fn ensure-window []
  (and love.window love.graphics love.event
       (or (love.window.isOpen)
           (let [(ok success) (pcall love.window.setMode 640 480)]
             (and ok success)))))

(fn reset-state []
  (when love.mouse
    (love.mouse.setVisible true)
    (love.mouse.setGrabbed false)
    (love.mouse.setRelativeMode false)
    (when (love.mouse.isCursorSupported)
      (love.mouse.setCursor)))
  (when love.joystick
    (each [_ joystick (ipairs (love.joystick.getJoysticks))]
      (joystick:setVibration)))
  (when love.audio (love.audio.stop))
  (love.graphics.reset)
  (love.graphics.setNewFont 14)
  (love.graphics.setColor palette.white)
  (love.graphics.origin))

(fn copy-to-clipboard [s]
  (when love.system (love.system.setClipboardText s)))

(fn draw [state]
  (love.graphics.clear palette.dark-red)
  (love.graphics.print (if (< (love.timer.getTime) state.message-expiry)
                           "Copied message to clipboard."
                           "Press Escape to quit. Press Ctrl+C to copy this message to the clipboard.")
                       16 16)
  (love.graphics.print state.trace 16 48)
  (love.graphics.present))

(fn make-main-loop [trace]
  (let [state {:trace trace :message nil :message-expiry 0}]
    (fn []
      (love.event.pump)
      (let [action (accumulate [action nil event a (love.event.poll)
                                &until action]
                     (case event
                       :quit :quit
                       :keypressed (case a
                                     :escape :quit
                                     (where :c
                                            (love.keyboard.isDown :lctrl :rctrl))
                                     :copy)))]
        (when (= action :copy)
          (copy-to-clipboard trace)
          (set state.message "Copied to clipboard.")
          (set state.message-expiry (+ (love.timer.getTime) 1)))
        (when (love.graphics.isActive)
          (draw state))
        (love.timer.sleep .1)
        (case action
          :quit 1)))))

(fn handler [message]
  (fn find-error-level [n]
    (let [frame-info (debug.getinfo n "S")]
      (case frame-info
        nil 1
        (where {: source}
               (or (= source crash-source)
                   (startswith source "=[love \"boot.lua\"]")))
        (find-error-level (+ n 1))
        _ n)))

  (let [level (+ (find-error-level 1)
                 ;; debug.traceback counts from the caller's frame, but
                 ;; fennel.traceback counts from its own
                 (if-dev 0 -1))
        trace (traceback (.. "error: " (tostring message)) level)]
    (print trace)
    (when (ensure-window)
      (reset-state)
      (make-main-loop trace))))

{: handler}
