def execute_p2p_transfer(ctx):
    saga_id = ctx.create_saga("P2P_TRANSFER")
    try:
        ctx.transition(saga_id, "INITIATED", "VALIDATING")
        ctx.validate_idempotency()
        ctx.validate_fraud()

        ctx.transition(saga_id, "VALIDATING", "DEBITING")
        ctx.debit_source_account()

        ctx.transition(saga_id, "DEBITING", "CREDITING")
        ctx.credit_destination_account()

        ctx.transition(saga_id, "CREDITING", "LEDGERING")
        ctx.write_double_entry_ledger()

        ctx.transition(saga_id, "LEDGERING", "COMPLETED")
        ctx.mark_transaction_completed()
        ctx.publish_outbox_event("txn.completed")
        return {"ok": True, "saga_id": saga_id}

    except Exception as exc:
        ctx.record_failure(str(exc))
        compensate_transfer(ctx, saga_id)
        return {"ok": False, "saga_id": saga_id, "error": str(exc)}


def compensate_transfer(ctx, saga_id):
    state = ctx.current_state(saga_id)
    if state in ("CREDITING", "LEDGERING", "COMPLETED"):
        return
    if state == "DEBITING":
        ctx.credit_source_account_compensation()
    ctx.transition(saga_id, state, "REVERSED")
    ctx.mark_transaction_reversed()
    ctx.publish_outbox_event("txn.reversed")
