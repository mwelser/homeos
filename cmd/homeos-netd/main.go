// Command homeos-netd is the HomeOS netd service: friend network: pairing, WireGuard mesh, relays and sharing.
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
		Name:        "homeos-netd",
		Description: "friend network: pairing, WireGuard mesh, relays and sharing",
		Run:         service.Idle,
	}))
}
