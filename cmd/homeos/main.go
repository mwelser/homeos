// Command homeos is the HomeOS command-line tool.
package main

import (
	"fmt"
	"io"
	"os"

	"github.com/mwelser/homeos/internal/buildinfo"
)

const usage = `homeos — HomeOS command-line tool

Usage:
  homeos <command>

Commands:
  version   print version information
  help      show this help
`

func main() {
	os.Exit(run(os.Args[1:], os.Stdout, os.Stderr))
}

func run(args []string, stdout, stderr io.Writer) int {
	if len(args) != 1 {
		_, _ = fmt.Fprint(stderr, usage)
		return 2
	}
	switch args[0] {
	case "version", "--version":
		_, _ = fmt.Fprintf(stdout, "homeos %s\n", buildinfo.Get())
		return 0
	case "help", "--help", "-h":
		_, _ = fmt.Fprint(stdout, usage)
		return 0
	default:
		_, _ = fmt.Fprintf(stderr, "homeos: unknown command %q\n\n%s", args[0], usage)
		return 2
	}
}
