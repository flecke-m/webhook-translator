# ---- build stage ----
FROM golang:1.27-alpine AS builder

WORKDIR /app
COPY go.mod ./
COPY *.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o webhook-translator .

# ---- runtime stage ----
FROM alpine:3.25

RUN apk add --no-cache ca-certificates

RUN addgroup -S app && adduser -S app -G app

WORKDIR /app
COPY --from=builder /app/webhook-translator .

USER app
EXPOSE 8080
ENTRYPOINT ["/app/webhook-translator"]
