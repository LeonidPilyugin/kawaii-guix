(define-module (kawaii packages legacy-launcher)
  #:use-module (guix packages)
  #:use-module ((gnu packages gcc) #:select (gcc))
  #:use-module (guix download)
  #:use-module (guix build-system copy)
  #:use-module (guix gexp)
  #:use-module (guix licenses)
  #:use-module (gnu packages java)
  #:use-module (gnu packages bash))

(define-public legacy-launcher
  (package
    (name "legacy-launcher")
    (version "latest")
    (source
     (origin
       (method url-fetch)
       (uri "https://dl.llaun.ch/legacy/bootstrap")
       (file-name "LegacyLauncher_legacy.jar")
       (sha256
        (base32
         "0cp99yj5gydqi4rfk1frihq6maq31sr6bl8lkj9lsnza653mprfi"))))
    (build-system copy-build-system)
    (arguments
     (list
      #:install-plan
      #~'(("LegacyLauncher_legacy.jar"
           "share/legacy-launcher/"))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda* (#:key inputs outputs #:allow-other-keys)
              (let* ((out (assoc-ref outputs "out"))
                     (java (search-input-file inputs "/bin/java"))
                     (bash (search-input-file inputs "/bin/bash"))
                     (java-home (dirname (dirname java)))
                     (stdcpp (search-input-file inputs "/lib/libstdc++.so.6"))
                     (bin (string-append out "/bin"))
                     (jar (string-append out
                                         "/share/legacy-launcher/"
                                         "LegacyLauncher_legacy.jar"))
                     (applications
                      (string-append out "/share/applications")))
                (mkdir-p bin)
                (mkdir-p applications)
                (stdcpp (search-input-file inputs "/lib/libstdc++.so.6"))
                (call-with-output-file
                  (string-append bin "/legacy-launcher")
                  (lambda (port)
                    (format port
                            "#!~a
export JAVA_HOME=~a
export PATH=~a/bin:$PATH
export LD_LIBRARY_PATH=~a${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
exec ~a -jar ~a \"$@\"
"
                            bash java-home java-home
                            (dirname stdcpp)
                            java jar)))
                (chmod (string-append bin "/legacy-launcher") #o755)
                (call-with-output-file
                    (string-append applications
                                   "/legacy-launcher.desktop")
                  (lambda (port)
                    (display
                     (string-append
                      "[Desktop Entry]\n"
                      "Name=Legacy Launcher\n"
                      "Comment=Minecraft Launcher\n"
                      "Exec=legacy-launcher\n"
                      "Terminal=false\n"
                      "Type=Application\n"
                      "Categories=Game;\n"
                      "Icon=java\n")
                     port)))))))))
    (inputs
     (list openjdk bash-minimal bash-minimal gcc:lib))
    (synopsis "Minecraft launcher")
    (description
     "Stable, fast and simple Minecraft launcher.")
    (home-page "https://llaun.ch")
    (license #f)))
