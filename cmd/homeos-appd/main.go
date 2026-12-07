// Command homeos-appd is the HomeOS appd service: app lifecycle on containerd with sandboxing and permissions.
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
		Name:        "homeos-appd",
		Description: "app lifecycle on containerd with sandboxing and permissions",
		Run:         service.Idle,
	}))
}
