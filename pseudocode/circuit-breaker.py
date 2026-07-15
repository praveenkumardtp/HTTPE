class CircuitBreaker:
    CLOSED = "CLOSED"
    OPEN = "OPEN"
    HALF_OPEN = "HALF_OPEN"

    def __init__(self, failure_threshold, reset_timeout_seconds):
        self.failure_threshold = failure_threshold
        self.reset_timeout_seconds = reset_timeout_seconds
        self.state = self.CLOSED
        self.failure_count = 0
        self.last_failure_at = None

    def allow_request(self, now_ts):
        if self.state == self.OPEN:
            if now_ts - self.last_failure_at >= self.reset_timeout_seconds:
                self.state = self.HALF_OPEN
                return True
            return False
        return True

    def on_success(self):
        self.state = self.CLOSED
        self.failure_count = 0
        self.last_failure_at = None

    def on_failure(self, now_ts):
        self.failure_count += 1
        self.last_failure_at = now_ts
        if self.failure_count >= self.failure_threshold:
            self.state = self.OPEN


def call_with_breaker(cb, now_ts, protected_call, fallback):
    if not cb.allow_request(now_ts):
        return fallback()
    try:
        result = protected_call()
        cb.on_success()
        return result
    except Exception:
        cb.on_failure(now_ts)
        return fallback()
