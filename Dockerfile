# syntax=docker/dockerfile:1

FROM golang:1.27.5-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/plumb .

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/plumb /plumb
EXPOSE 8080
ENTRYPOINT ["/plumb"]
CMD ["relay"]
