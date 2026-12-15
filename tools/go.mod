module github.com/tf63/mot/tools

go 1.27

require (
	github.com/go-delve/delve v1.26.0
	github.com/golangci/golangci-lint/v2 v2.16.0
	golang.org/x/tools/gopls v0.21.1
)

tool (
	github.com/go-delve/delve/cmd/dlv
	github.com/golangci/golangci-lint/v2/cmd/golangci-lint
	golang.org/x/tools/gopls
)
