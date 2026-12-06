(fn startswith [s prefix]
  (= (string.sub s 1 (length prefix)) prefix))

{: startswith}
