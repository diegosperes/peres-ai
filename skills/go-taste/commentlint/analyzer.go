package commentlint

import (
	"go/ast"
	"go/token"
	"strings"
	"unicode"
	"unicode/utf8"

	"golang.org/x/tools/go/analysis"
)

var Analyzer = &analysis.Analyzer{
	Name: "commentlint",
	Doc:  "reports comments inside function bodies",
	Run:  run,
}

func run(pass *analysis.Pass) (any, error) {
	type interval struct{ open, close token.Pos }
	for _, file := range pass.Files {
		var bodies []interval
		ast.Inspect(file, func(node ast.Node) bool {
			var body *ast.BlockStmt
			switch node := node.(type) {
			case *ast.FuncDecl:
				body = node.Body
			case *ast.FuncLit:
				body = node.Body
			}
			if body != nil {
				bodies = append(bodies, interval{body.Lbrace, body.Rbrace})
			}
			return true
		})
		for _, group := range file.Comments {
			for _, comment := range group.List {
				if isNolint(comment.Text) {
					continue
				}
				for _, body := range bodies {
					if body.open < comment.Pos() && comment.Pos() < body.close {
						pass.Reportf(comment.Pos(), "remove comment from function body; express intent in code")
						break
					}
				}
			}
		}
	}
	return nil, nil
}

func isNolint(text string) bool {
	const prefix = "//nolint"
	if !strings.HasPrefix(text, prefix) {
		return false
	}
	rest := text[len(prefix):]
	if rest == "" || rest[0] == ':' {
		return true
	}
	r, _ := utf8.DecodeRuneInString(rest)
	return unicode.IsSpace(r)
}
