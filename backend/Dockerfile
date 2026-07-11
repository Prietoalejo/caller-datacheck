# ==========================================
# STAGE 1: Build
# ==========================================
FROM golang:1.24-alpine AS builder

WORKDIR /app

# Download dependencies first (leverages Docker layer caching)
COPY go.mod go.sum ./
RUN go mod download

# Copy the rest of the source code
COPY . .

# Build a statically linked binary (CGO_ENABLED=0 ensures portability
# and compatibility with the pure-Go MySQL driver — no libc needed)
# -w -s flags strip debugging information to reduce binary size
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -ldflags="-w -s" -o server ./cmd/server/main.go

# ==========================================
# STAGE 2: Production
# ==========================================
FROM scratch

WORKDIR /

# CA Certificates are strictly required for HTTPS requests (Twilio, AI APIs)
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/

# Copy the compiled binary from the builder stage
COPY --from=builder /app/server .

# Document the port (Matches HTTP_PORT from .env)
EXPOSE 30021

# Execute the binary
CMD ["/server"]