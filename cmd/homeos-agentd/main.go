// Command homeos-agentd is the HomeOS agentd service: MCP server for agents with capability tokens and confirmations.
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
		Name:        "homeos-agentd",
		Description: "MCP server for agents with capability tokens and confirmations",
		Run:         service.Idle,
	}))
}
