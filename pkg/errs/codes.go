package errs

// Error codes must stay in lockstep with docs/api.md §4.
// Numeric layout:
//
//	0       Success.
//	4xxxx   Client-caused (4xyyy mirrors HTTP 4xy).
//	5xxxx   Server-caused (5xyyy mirrors HTTP 5xy).
//
// Add new codes here first, reference them from business code — never ship
// bare ints.
const (
	CodeOK = 0

	// ---- 4xx: caller mistakes ----
	CodeInvalidArgument  = 40001
	CodeUnauthenticated  = 40101
	CodePermissionDenied = 40301
	CodeNotFound         = 40401
	CodeConflict         = 40901
	CodeRateLimited      = 42901

	// ---- 5xx: server problems ----
	CodeInternal    = 50001
	CodeUnavailable = 50301
)

// DefaultMessage returns the short English message associated with a code.
// It is stable and safe to include in API responses.
func DefaultMessage(code int) string {
	switch code {
	case CodeOK:
		return "ok"
	case CodeInvalidArgument:
		return "invalid argument"
	case CodeUnauthenticated:
		return "unauthenticated"
	case CodePermissionDenied:
		return "permission denied"
	case CodeNotFound:
		return "not found"
	case CodeConflict:
		return "conflict"
	case CodeRateLimited:
		return "rate limited"
	case CodeInternal:
		return "internal error"
	case CodeUnavailable:
		return "service unavailable"
	default:
		return "unknown"
	}
}
