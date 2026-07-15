def debit_account(db, account_id, amount, expected_currency, txn_id):
    for attempt in range(5):
        row = db.query_one(
            """
            SELECT account_id, available_balance, ledger_balance, version, currency, status
            FROM accounts
            WHERE account_id = %s
            """,
            [account_id],
        )

        if row is None:
            return {"ok": False, "reason": "ACCOUNT_NOT_FOUND"}
        if row["status"] != "ACTIVE":
            return {"ok": False, "reason": "ACCOUNT_NOT_ACTIVE"}
        if row["currency"] != expected_currency:
            return {"ok": False, "reason": "CURRENCY_MISMATCH"}
        if row["available_balance"] < amount:
            return {"ok": False, "reason": "INSUFFICIENT_BALANCE"}

        updated = db.execute(
            """
            UPDATE accounts
            SET available_balance = available_balance - %s,
                ledger_balance = ledger_balance - %s,
                version = version + 1,
                updated_at = now()
            WHERE account_id = %s
              AND version = %s
              AND available_balance >= %s
            """,
            [amount, amount, account_id, row["version"], amount],
        )

        if updated == 1:
            db.execute(
                "INSERT INTO ledger_entries (ledger_entry_id, transaction_id, account_id, entry_type, amount, currency, created_at, reference_type, reference_id) VALUES (gen_random_uuid(), %s, %s, 'DEBIT', %s, %s, now(), 'TRANSACTION', %s)",
                [txn_id, account_id, amount, expected_currency, txn_id],
            )
            return {"ok": True}

    return {"ok": False, "reason": "OCC_RETRY_EXHAUSTED"}
