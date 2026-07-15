def handle_idempotent_request(redis_client, db, idempotency_key, request_hash, execute_fn, ttl_seconds=86400):
    cache_key = f"idem:{idempotency_key}"
    existing = redis_client.get(cache_key)

    if existing is not None:
        if existing["request_hash"] != request_hash:
            return {"ok": False, "status": 409, "reason": "IDEMPOTENCY_KEY_REUSED_WITH_DIFFERENT_PAYLOAD"}
        return {"ok": True, "status": 200, "result": existing["result"], "replayed": True}

    lock_acquired = redis_client.setnx(cache_key + ":lock", "1", ex=30)
    if not lock_acquired:
        return {"ok": False, "status": 409, "reason": "REQUEST_IN_PROGRESS"}

    try:
        txn = db.query_one("SELECT transaction_id, status FROM transactions WHERE idempotency_key = %s", [idempotency_key])
        if txn is not None:
            result = {"transaction_id": txn["transaction_id"], "status": txn["status"]}
            redis_client.set(cache_key, {"request_hash": request_hash, "result": result}, ex=ttl_seconds)
            return {"ok": True, "status": 200, "result": result, "replayed": True}

        result = execute_fn()
        redis_client.set(cache_key, {"request_hash": request_hash, "result": result}, ex=ttl_seconds)
        return {"ok": True, "status": 201, "result": result, "replayed": False}
    finally:
        redis_client.delete(cache_key + ":lock")
