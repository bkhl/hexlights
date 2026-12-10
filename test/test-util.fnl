(local t (require :faith))

(local util (require :util))

(fn test-startswith-prefix-match []
  (t.is (util.startswith "foo123" "foo")))

(fn test-startswith-prefix-no-match []
  (t.is (not (util.startswith "foo123" "bar"))))

(fn test-startswith-empty-string []
  (t.is (not (util.startswith "" "foo"))))

(fn test-startswith-empty-prefix []
  (t.is (util.startswith "foo" "")))

(fn test-startswith-empty-string-and-prefix []
  (t.is (util.startswith "" "")))

(fn test-startswith-prefix-longer-than-string []
  (t.is (not (util.startswith "foo" "foo123"))))

(fn test-startswith-prefix-not-pattern-match []
  (t.is (util.startswith "foo..." "foo.")))

(fn test-startswith-prefix-not-pattern-no-match []
  (t.is (not (util.startswith "foo123" "foo."))))

{: test-startswith-prefix-match
 : test-startswith-prefix-no-match
 : test-startswith-empty-string
 : test-startswith-empty-prefix
 : test-startswith-empty-string-and-prefix
 : test-startswith-prefix-longer-than-string
 : test-startswith-prefix-not-pattern-match
 : test-startswith-prefix-not-pattern-no-match}
