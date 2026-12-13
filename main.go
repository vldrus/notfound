package main

import (
	"crypto/tls"
	"flag"
	"log"
	"net/http"
	"runtime"
	"strings"
	"sync/atomic"
	"time"
)

var build string = ""

func main() {
	if strings.TrimSpace(build) == "" {
		build = "unknown"
	}

	addr := flag.String("a", ":8443",    "Listen address")
	cert := flag.String("c", "cert.crt", "Public key file")
	key  := flag.String("k", "cert.key", "Private key file")

	flag.Parse()

	log.Println("NotFound started", "(", build, "-", runtime.Version(), ")")
	log.Println("Listening at", *addr, "with", *cert, "and", *key)

	var store atomic.Pointer[tls.Certificate]

	server := http.Server{
		TLSConfig: &tls.Config{
			GetCertificate: func(*tls.ClientHelloInfo) (*tls.Certificate, error) {
				c, err := tls.LoadX509KeyPair(*cert, *key)
				if err == nil {
					store.Store(&c)
				}
				return store.Load(), nil
			},
		},
		IdleTimeout:  30 * time.Second,
		ReadTimeout:  05 * time.Second,
		WriteTimeout: 05 * time.Second,
		Addr:         *addr,
		Handler:      http.NotFoundHandler(),
	}

	log.Fatalln(server.ListenAndServeTLS("", ""))
}
