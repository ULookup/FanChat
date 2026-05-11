package errs

import (
	"errors"
	"fmt"
)

// Error is the canonical application error used across all FanChat services.
// It is safe to wrap with fmt.Errorf("%w", err) — unwrapping preserves both
// the code and the underlying cause.
type Error struct {
	Code    int
	Message string
	Cause   error
}

// New constructs an Error from a code and message. If message is empty we
// fall back to the registered default message for the code.
func New(code int, message string) *Error {
	if message == "" {
		message = DefaultMessage(code)
	}
	return &Error{Code: code, Message: message}
}

// Wrap attaches an underlying cause to a new Error built from code/message.
func Wrap(code int, message string, cause error) *Error {
	if message == "" {
		message = DefaultMessage(code)
	}
	return &Error{Code: code, Message: message, Cause: cause}
}

// Error implements the error interface.
func (e *Error) Error() string {
	if e == nil {
		return "<nil errs.Error>"
	}
	if e.Cause != nil {
		return fmt.Sprintf("code=%d msg=%s cause=%v", e.Code, e.Message, e.Cause)
	}
	return fmt.Sprintf("code=%d msg=%s", e.Code, e.Message)
}

// Unwrap exposes the wrapped cause to errors.Is / errors.As.
func (e *Error) Unwrap() error { return e.Cause }

// IsCode reports whether err (or any wrapped cause) is an *Error whose code
// equals code.
func IsCode(err error, code int) bool {
	var e *Error
	if errors.As(err, &e) {
		return e.Code == code
	}
	return false
}
