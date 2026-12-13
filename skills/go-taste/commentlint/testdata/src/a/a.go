// Package a has outside comments.
package a

// f is documented outside its body.
func f() { /* bad */ }

func trailing() {
	x := 1; _ = x // bad
} // outside

func nested() {
	// first
	// second
	fn := func() {
		// inner
	}
	_ = fn
	// outer after literal
}

func directives() {
	//nolint
	//nolint:commentlint // reason
	//nolint reason
	//nolintfoo
	/*nolint*/
}

type thing struct{}

func (thing) method() { /* multi
line block */ }

func empty() {}

func boundaries() {/* after open */} // after close

func stringValue() {
	s := "// not a comment"
	_ = s
}
