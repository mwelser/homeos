// Package buildinfo reports version information about the running binary.
//
// Version is set at build time via -ldflags; commit and Go version are read
// from the build information the Go toolchain embeds in every binary.
package buildinfo

import (
	"fmt"
	"runtime/debug"
)

// Version is the release version. It is overridden at build time with
// -ldflags "-X github.com/mwelser/homeos/internal/buildinfo.Version=<version>".
var Version = "dev"

// Info describes the running binary.
type Info struct {
	Version   string
	Commit    string
	Modified  bool
	GoVersion string
}

// Get returns the build information of the running binary.
func Get() Info {
	info := Info{Version: Version, Commit: "unknown", GoVersion: "unknown"}
	bi, ok := debug.ReadBuildInfo()
	if !ok {
		return info
	}
	info.GoVersion = bi.GoVersion
	for _, s := range bi.Settings {
		switch s.Key {
		case "vcs.revision":
			info.Commit = s.Value
		case "vcs.modified":
			info.Modified = s.Value == "true"
		}
	}
	return info
}

// String formats the information on a single line, e.g.
// "dev (commit 1a2b3c4, go1.27.3)".
func (i Info) String() string {
	commit := i.Commit
	if len(commit) > 12 {
		commit = commit[:12]
	}
	if i.Modified {
		commit += "-dirty"
	}
	return fmt.Sprintf("%s (commit %s, %s)", i.Version, commit, i.GoVersion)
}
