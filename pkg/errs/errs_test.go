package errs

import (
	"errors"
	"fmt"
	"testing"
)

func TestNewAndWrap(t *testing.T) {
	e := New(CodeInvalidArgument, "")
	if e.Code != CodeInvalidArgument {
		t.Fatalf("want %d got %d", CodeInvalidArgument, e.Code)
	}
	if e.Message != DefaultMessage(CodeInvalidArgument) {
		t.Fatalf("default message not applied: %q", e.Message)
	}

	root := errors.New("boom")
	w := Wrap(CodeInternal, "dial failed", root)
	if !errors.Is(w, root) {
		t.Fatalf("errors.Is should traverse Cause")
	}
	if !IsCode(w, CodeInternal) {
		t.Fatalf("IsCode should match on wrapped *Error")
	}

	chained := fmt.Errorf("outer: %w", w)
	if !IsCode(chained, CodeInternal) {
		t.Fatalf("IsCode should see through fmt.Errorf wrap")
	}
}
