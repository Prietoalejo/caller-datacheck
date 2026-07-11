package config

import (
	"fmt"
	"os"
)

// Config centralizes all application configuration read from
// environment variables. No other package should call os.Getenv
// directly — everything goes through here.
type Config struct {
	AppEnv        string // "development" | "staging" | "production"
	HTTPPort      string
	RunMigrations bool // If true, applies pending migrations on startup
	DB            DBConfig
}

// DBConfig holds the connection data for the MySQL database.
type DBConfig struct {
	Host     string
	Port     string
	User     string
	Password string
	Name     string
}

// Load reads and validates required environment variables.
// Returns an error (never panics) if something critical is missing —
// the caller decides whether that's fatal for server startup.
func Load() (*Config, error) {
	cfg := &Config{
		AppEnv:        getEnv("APP_ENV", "development"),
		HTTPPort:      getEnv("HTTP_PORT", "30021"),
		RunMigrations: getEnv("RUN_MIGRATIONS", "false") == "true",
		DB: DBConfig{
			Host:     os.Getenv("DB_HOST"),
			Port:     getEnv("DB_PORT", "3306"),
			User:     os.Getenv("DB_USER"),
			Password: os.Getenv("DB_PASSWORD"),
			Name:     os.Getenv("DB_DATABASE"),
		},
	}

	if err := cfg.validate(); err != nil {
		return nil, err
	}

	return cfg, nil
}

// validate ensures DB credentials are present. Connection reachability
// is NOT validated here — that's the database package's job, with retries.
func (c *Config) validate() error {
	missing := []string{}

	if c.DB.Host == "" {
		missing = append(missing, "DB_HOST")
	}
	if c.DB.User == "" {
		missing = append(missing, "DB_USER")
	}
	if c.DB.Password == "" {
		missing = append(missing, "DB_PASSWORD")
	}
	if c.DB.Name == "" {
		missing = append(missing, "DB_DATABASE")
	}

	if len(missing) > 0 {
		return fmt.Errorf("missing required environment variables: %v", missing)
	}

	return nil
}

// getEnv returns the environment variable value, or a fallback
// if not set. Only for NON-critical variables.
func getEnv(key, fallback string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return fallback
}