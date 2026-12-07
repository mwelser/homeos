// Command homeos-init is the HomeOS init service: PID 1: boot sequence, unlock flow and service supervision.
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
		Name:        "homeos-init",
		Description: "PID 1: boot sequence, unlock flow and service supervision",
		Run:         service.Idle,
	}))
}
