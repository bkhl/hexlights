(local t (require :faith))

(local default-modules [:test-util])

(fn love.load [arg]
  (t.run (if (< 0 (length arg)) arg default-modules))
  (os.exit 0))
