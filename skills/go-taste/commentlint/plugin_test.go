package commentlint

import (
	"testing"

	"github.com/golangci/plugin-module-register/register"
)

func TestPluginRegistration(t *testing.T) {
	constructor, err := register.GetPlugin("commentlint")
	if err != nil {
		t.Fatalf("get plugin: %v", err)
	}
	plugin, err := constructor(nil)
	if err != nil {
		t.Fatalf("construct plugin: %v", err)
	}
	analyzers, err := plugin.BuildAnalyzers()
	if err != nil {
		t.Fatalf("build analyzers: %v", err)
	}
	if len(analyzers) != 1 || analyzers[0] != Analyzer {
		t.Fatalf("analyzers = %v, want exactly Analyzer", analyzers)
	}
	if mode := plugin.GetLoadMode(); mode != register.LoadModeSyntax {
		t.Errorf("load mode = %q, want %q", mode, register.LoadModeSyntax)
	}
}
