base as (
    select r.id as reconciliationid
    from
        deel_treasury.reconciliations as r
    inner join deel_treasury.financial_transactions as ft
        on
            r.id = ft.reconciliationid
            and ft.deletedat is NULL
            and not ft._fivetran_deleted
    inner join deel_public.withdrawal as w
        on
            r.deelplatformid = w.id
            and r.deelplatformtype = 'Withdrawal'
            and w.purpose = 'client_refund'
            and not w._fivetran_deleted
    -- refund is a receipt
    inner join deel_public.transaction as t on w.internal_tx_id = t.id
    inner join deel_public.invoice as refund_receipt
        on refund_receipt.id::text = t.item_id::text
        -- using refund receipt get to the refund invoice
        and refund_receipt.deleted_at is NULL
    inner join deel_public.invoice as refund_invoice
        on refund_invoice.root_invoice_id = refund_receipt.id
        -- using refund_for we get to the deposit invoice for CLIENT side.
        and refund_invoice.deleted_at is NULL
    inner join deel_public.invoice as msa_i
        on msa_i.id = refund_invoice.refund_for
        -- using hourly reports we go to the CONTRACTOR side for the client
        and msa_i.deleted_at is NULL
    inner join deel_public.hourly_report as hr on msa_i.id = hr.invoice_id
    inner join deel_public.invoice as contractor_invoice
        on
            hr.shield_source_invoice_id = contractor_invoice.id
            and contractor_invoice.deleted_at is NULL -- We join with shield_deposit_refund on the contract id to check if there is deposit refund for that contract.
    inner join
        deel_public.shield_deposit_refunds as sdr
        on contractor_invoice.contract_id = sdr.contract_id
    inner join
        deel_public.legalentities as le
        on refund_invoice.recipient_legal_entity_id = le.id
    inner join
        deel_treasury.financial_accounts as fa
        on ft.financialaccountid = fa.id
    where
        r.isreconciled
        and contractor_invoice.type = 'SHIELD_DEPOSIT'
        and sdr.refund_status = 'PAID'
        and r.deletedat is NULL
        and not r._fivetran_deleted
        AND FT.createdat = :daterange
),

netsuite_data_shield_deposit_refund as (
    select
        je.id,
        je.externalid,
        je.custbodytms_reconciliation_id as reconciliation_id
    from
        netsuite2.transaction as je
    where
        not je._fivetran_deleted
        and je.externalid like '%SHIELD_DEPOSIT_REFUND%'
        and je.custbodytms_reconciliation_id is not NULL
        and not je.isreversal
        and je.reversaldate is NULL
),

agg as (
    select
        'shield_deposit_refund' as event_type,
        iff(netsuite_data_shield_deposit_refund.id is not NULL, TRUE, FALSE)
            as is_migrated,
        count(distinct base.reconciliationid)
    from
        base
    left join
        netsuite_data_shield_deposit_refund
        on
            netsuite_data_shield_deposit_refund.reconciliation_id::text
            = reconciliationid::text
    group by all
),