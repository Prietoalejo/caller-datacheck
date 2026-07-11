package database

import (
	"context"
	"database/sql"
	"fmt"
	"log/slog"
	"time"

	_ "github.com/go-sql-driver/mysql" // Pure Go driver — required for CGO_ENABLED=0 / FROM scratch
	"gitlab.nixps.net/dev-team5/caller-datacheck/backend/internal/config"
)

const (
	maxPingRetries = 5
	retryBaseDelay = 2 * time.Second
	maxOpenConns   = 25
	maxIdleConns   = 25
	connMaxLife    = 5 * time.Minute
)

// NewMySQLPool opens a connection pool to the MySQL database.
// Retries the initial ping with backoff before giving up, since the
// database (local Docker service or remote) may not be immediately
// reachable when the container starts.
func NewMySQLPool(cfg config.DBConfig) (*sql.DB, error) {
	dsn := fmt.Sprintf(
		"%s:%s@tcp(%s:%s)/%s?parseTime=true&loc=UTC&timeout=5s",
		cfg.User, cfg.Password, cfg.Host, cfg.Port, cfg.Name,
	)

	db, err := sql.Open("mysql", dsn)
	if err != nil {
		return nil, fmt.Errorf("failed to open mysql connection: %w", err)
	}

	// Pool limits sized for bulk/ETL processing without exhausting
	// connections on the MySQL side.
	db.SetMaxOpenConns(maxOpenConns)
	db.SetMaxIdleConns(maxIdleConns)
	db.SetConnMaxLifetime(connMaxLife)

	if err := pingWithRetry(db); err != nil {
		db.Close()
		return nil, err
	}

	slog.Info("MySQL connection pool established", "host", cfg.Host, "database", cfg.Name)
	return db, nil
}

// pingWithRetry confirms real connectivity to the database, with
// linear backoff. Never panics: if all attempts fail, returns an
// error and lets the caller decide how to react.
func pingWithRetry(db *sql.DB) error {
	var lastErr error

	for attempt := 1; attempt <= maxPingRetries; attempt++ {
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		lastErr = db.PingContext(ctx)
		cancel()

		if lastErr == nil {
			return nil
		}

		slog.Warn("MySQL ping failed, retrying",
			"attempt", attempt,
			"max_attempts", maxPingRetries,
			"error", lastErr.Error(),
		)

		time.Sleep(retryBaseDelay * time.Duration(attempt))
	}

	return fmt.Errorf("could not reach MySQL after %d attempts: %w", maxPingRetries, lastErr)
}