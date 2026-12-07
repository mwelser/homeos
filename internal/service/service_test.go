package service

import (
	"bytes"
	"context"
	"errors"
	"log/slog"
	"strings"
	"syscall"
	"testing"
	"time"
)

func opts(args []string, run RunFunc) (Options, *bytes.Buffer, *bytes.Buffer) {
	var stdout, stderr bytes.Buffer
	return Options{
		Name:        "homeos-test",
		Description: "test service",
		Run:         run,
		Args:        args,
		Stdout:      &stdout,
		Stderr:      &stderr,
	}, &stdout, &stderr
}

func TestVersion(t *testing.T) {
	o, stdout, _ := opts([]string{"--version"}, Idle)
	if code := Run(context.Background(), o); code != ExitOK {
		t.Fatalf("exit code = %d, want %d", code, ExitOK)
	}
	if !strings.HasPrefix(stdout.String(), "homeos-test ") {
		t.Fatalf("stdout = %q, want version line", stdout.String())
	}
}

func TestHelp(t *testing.T) {
	o, _, stderr := opts([]string{"--help"}, Idle)
	if code := Run(context.Background(), o); code != ExitOK {
		t.Fatalf("exit code = %d, want %d", code, ExitOK)
	}
	if !strings.Contains(stderr.String(), "test service") {
		t.Fatalf("help output missing description: %q", stderr.String())
	}
}

func TestUsageErrors(t *testing.T) {
	tests := []struct {
		name string
		args []string
	}{
		{"unknown flag", []string{"--nope"}},
		{"invalid log level", []string{"--log-level", "loud"}},
		{"invalid log format", []string{"--log-format", "xml"}},
		{"positional argument", []string{"extra"}},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			o, _, _ := opts(tt.args, Idle)
			if code := Run(context.Background(), o); code != ExitUsage {
				t.Fatalf("exit code = %d, want %d", code, ExitUsage)
			}
		})
	}
}

func TestMissingRunFunc(t *testing.T) {
	o, _, _ := opts([]string{}, nil)
	if code := Run(context.Background(), o); code != ExitFailure {
		t.Fatalf("exit code = %d, want %d", code, ExitFailure)
	}
}

func TestCleanShutdownOnCancel(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	o, _, stderr := opts([]string{"--log-format", "text"}, Idle)

	done := make(chan int, 1)
	go func() { done <- Run(ctx, o) }()
	cancel()

	select {
	case code := <-done:
		if code != ExitOK {
			t.Fatalf("exit code = %d, want %d", code, ExitOK)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("service did not stop after cancel")
	}
	for _, want := range []string{"msg=started", "msg=stopped", "service=homeos-test"} {
		if !strings.Contains(stderr.String(), want) {
			t.Errorf("log missing %q: %s", want, stderr.String())
		}
	}
}

func TestRunErrorExitsWithFailure(t *testing.T) {
	failing := func(context.Context, *slog.Logger) error { return errors.New("boom") }
	o, _, stderr := opts([]string{}, failing)
	if code := Run(context.Background(), o); code != ExitFailure {
		t.Fatalf("exit code = %d, want %d", code, ExitFailure)
	}
	if !strings.Contains(stderr.String(), "boom") {
		t.Fatalf("error not logged: %s", stderr.String())
	}
}

func TestCanceledErrorWithoutCancellationIsFailure(t *testing.T) {
	// A RunFunc returning context.Canceled although the service context was
	// not cancelled indicates a bug and must not be reported as success.
	bogus := func(context.Context, *slog.Logger) error { return context.Canceled }
	o, _, _ := opts([]string{}, bogus)
	if code := Run(context.Background(), o); code != ExitFailure {
		t.Fatalf("exit code = %d, want %d", code, ExitFailure)
	}
}

func TestMainStopsOnSIGTERM(t *testing.T) {
	started := make(chan struct{})
	run := func(ctx context.Context, log *slog.Logger) error {
		close(started)
		return Idle(ctx, log)
	}
	o, _, _ := opts([]string{}, run)

	done := make(chan int, 1)
	go func() { done <- Main(o) }()

	select {
	case <-started:
	case <-time.After(5 * time.Second):
		t.Fatal("service did not start")
	}
	if err := syscall.Kill(syscall.Getpid(), syscall.SIGTERM); err != nil {
		t.Fatalf("send SIGTERM: %v", err)
	}

	select {
	case code := <-done:
		if code != ExitOK {
			t.Fatalf("exit code = %d, want %d", code, ExitOK)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("service did not stop after SIGTERM")
	}
}
