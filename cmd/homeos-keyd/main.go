// Command homeos-keyd is the HomeOS keyd service: key management: generate, seal, unseal and use keys; never exports them.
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
		Name:        "homeos-keyd",
		Description: "key management: generate, seal, unseal and use keys; never exports them",
		Run:         service.Idle,
	}))
}
