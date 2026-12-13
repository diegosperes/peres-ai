package commentlint

import (
	"go/ast"
	"go/parser"
	"go/token"
	"reflect"
	"testing"

	"golang.org/x/tools/go/analysis"
)

func TestAnalyzer(t *testing.T) {
	fset := token.NewFileSet()
	file, err := parser.ParseFile(fset, "testdata/src/a/a.go", nil, parser.ParseComments)
	if err != nil {
		t.Fatal(err)
	}
	type diagnostic struct {
		line, column int
		message      string
	}
	var got []diagnostic
	pass := &analysis.Pass{
		Fset:  fset,
		Files: []*ast.File{file},
		Report: func(d analysis.Diagnostic) {
			pos := fset.Position(d.Pos)
			got = append(got, diagnostic{pos.Line, pos.Column, d.Message})
		},
	}
	if _, err := Analyzer.Run(pass); err != nil {
		t.Fatal(err)
	}
	const message = "remove comment from function body; express intent in code"
	want := []diagnostic{
		{5, 12, message},
		{8, 16, message},
		{12, 2, message},
		{13, 2, message},
		{15, 3, message},
		{18, 2, message},
		{25, 2, message},
		{26, 2, message},
		{31, 25, message},
		{36, 20, message},
	}
	if !reflect.DeepEqual(got, want) {
		t.Errorf("diagnostics:\n got %#v\nwant %#v", got, want)
	}
}
