package buildinfo

import (
	"strings"
	"testing"
)

func TestGetDefaults(t *testing.T) {
	info := Get()
	if info.Version != Version {
		t.Fatalf("Version = %q, want %q", info.Version, Version)
	}
	if info.GoVersion == "" {
		t.Fatal("GoVersion is empty")
	}
}

func TestString(t *testing.T) {
	tests := []struct {
		name string
		info Info
		want string
	}{
		{
			name: "short commit",
			info: Info{Version: "1.0.0", Commit: "abc", GoVersion: "go1.27.3"},
			want: "1.0.0 (commit abc, go1.27.3)",
		},
		{
			name: "long commit is shortened",
			info: Info{Version: "dev", Commit: "0123456789abcdef0123", GoVersion: "go1.27.3"},
			want: "dev (commit 0123456789ab, go1.27.3)",
		},
		{
			name: "modified tree is marked",
			info: Info{Version: "dev", Commit: "abc", Modified: true, GoVersion: "go1.27.3"},
			want: "dev (commit abc-dirty, go1.27.3)",
		},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if got := tt.info.String(); got != tt.want {
				t.Fatalf("String() = %q, want %q", got, tt.want)
			}
		})
	}
}

func TestStringContainsVersion(t *testing.T) {
	if !strings.Contains(Get().String(), Version) {
		t.Fatal("String() does not contain Version")
	}
}
