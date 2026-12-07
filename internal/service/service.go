// Package service provides the common start-up frame for all HomeOS
// services: flag parsing, structured logging, signal handling and exit codes.
//
// A service only implements a RunFunc. The frame cancels the context on
// SIGINT or SIGTERM; the RunFunc must then return promptly.
package service

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"io"
	"log/slog"
	"os"
	"os/signal"
	"strings"
	"syscall"

	"github.com/mwelser/homeos/internal/buildinfo"
)

// Exit codes returned by Main.
const (
	ExitOK      = 0
	ExitFailure = 1
	ExitUsage   = 2
)

// RunFunc is the body of a service. It must return when ctx is cancelled.
// Returning ctx.Err() after cancellation counts as a clean shutdown.
type RunFunc func(ctx context.Context, log *slog.Logger) error

// Options configure a service.
type Options struct {
	// Name of the binary, e.g. "homeos-keyd".
	Name string
	// Description is a one-line summary shown in --help.
	Description string
	// Run is the service body. Required.
	Run RunFunc

	// Args are the command-line arguments without the program name.
	// Defaults to os.Args[1:].
	Args []string
	// Stdout and Stderr default to os.Stdout and os.Stderr.
	Stdout io.Writer
	Stderr io.Writer
}

// Main runs a service until it returns or receives SIGINT/SIGTERM and
// returns the process exit code. Call it as os.Exit(service.Main(opts)).
func Main(opts Options) int {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	return Run(ctx, opts)
}

// Run is Main without signal handling. The service stops when ctx is
// cancelled. It is exported for tests and for embedding.
func Run(ctx context.Context, opts Options) int {
	if opts.Args == nil {
		opts.Args = os.Args[1:]
	}
	if opts.Stdout == nil {
		opts.Stdout = os.Stdout
	}
	if opts.Stderr == nil {
		opts.Stderr = os.Stderr
	}
	if opts.Run == nil {
		_, _ = fmt.Fprintf(opts.Stderr, "%s: no run function configured\n", opts.Name)
		return ExitFailure
	}

	fs := flag.NewFlagSet(opts.Name, flag.ContinueOnError)
	fs.SetOutput(opts.Stderr)
	fs.Usage = func() {
		_, _ = fmt.Fprintf(fs.Output(), "%s — %s\n\nUsage: %s [flags]\n\nFlags:\n", opts.Name, opts.Description, opts.Name)
		fs.PrintDefaults()
	}
	showVersion := fs.Bool("version", false, "print version and exit")
	logLevel := fs.String("log-level", "info", "log level: debug, info, warn, error")
	logFormat := fs.String("log-format", "json", "log format: json, text")

	if err := fs.Parse(opts.Args); err != nil {
		if errors.Is(err, flag.ErrHelp) {
			return ExitOK
		}
		return ExitUsage
	}
	if fs.NArg() > 0 {
		_, _ = fmt.Fprintf(opts.Stderr, "%s: unexpected arguments: %s\n", opts.Name, strings.Join(fs.Args(), " "))
		return ExitUsage
	}
	if *showVersion {
		_, _ = fmt.Fprintf(opts.Stdout, "%s %s\n", opts.Name, buildinfo.Get())
		return ExitOK
	}

	logger, err := newLogger(opts.Stderr, *logLevel, *logFormat)
	if err != nil {
		_, _ = fmt.Fprintf(opts.Stderr, "%s: %v\n", opts.Name, err)
		return ExitUsage
	}
	logger = logger.With("service", opts.Name)

	info := buildinfo.Get()
	logger.Info("started", "version", info.Version, "commit", info.Commit)

	err = opts.Run(ctx, logger)
	switch {
	case err == nil, errors.Is(err, context.Canceled) && ctx.Err() != nil:
		logger.Info("stopped")
		return ExitOK
	default:
		logger.Error("stopped with error", "error", err)
		return ExitFailure
	}
}

// Idle is a RunFunc that does nothing until the context is cancelled.
// It is the placeholder body for services that are not implemented yet.
func Idle(ctx context.Context, _ *slog.Logger) error {
	<-ctx.Done()
	return ctx.Err()
}

func newLogger(w io.Writer, level, format string) (*slog.Logger, error) {
	var lvl slog.Level
	if err := lvl.UnmarshalText([]byte(level)); err != nil {
		return nil, fmt.Errorf("invalid log level %q: %w", level, err)
	}
	hopts := &slog.HandlerOptions{Level: lvl}
	switch format {
	case "json":
		return slog.New(slog.NewJSONHandler(w, hopts)), nil
	case "text":
		return slog.New(slog.NewTextHandler(w, hopts)), nil
	default:
		return nil, fmt.Errorf("invalid log format %q: want json or text", format)
	}
}
