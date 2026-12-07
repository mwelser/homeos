// Command homeos-policyd is the HomeOS policyd service: single authority for access decisions and the audit log.
//
// Placeholder: the service starts, logs and waits for SIGTERM. Functionality
// follows the roadmap in docs/roadmap.md.
package main

import (
	"os"

	"github.com/mwelser/homeos/internal/service"
)

func main() {
	os.Exit(service.Main(service.Options{
		Name:        "homeos-policyd",
		Description: "single authority for access decisions and the audit log",
		Run:         service.Idle,
	}))
}
