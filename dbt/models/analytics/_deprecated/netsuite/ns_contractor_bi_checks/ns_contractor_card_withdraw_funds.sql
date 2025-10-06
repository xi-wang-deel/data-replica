{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"],
    enabled = false
) }}


--  Deel card Contractor Withdraw funds  (row 378 - Event 2) - TMS check is excluded since we dont have data for this event there

select
    ci.je_event_type,
    ci.transaction_id,
    ci.entity_id,
    ci.journal_entry_id,
    ci.journal_type_id,
    ci.invoice_type,
    ci.transaction_memo,
    ci.account_name,
    ci.account_type_name,
    ci.account_id,
    ci.account_number,
    ci.transaction_date,
    ci.deel_platform_legal_entity_id as deel_platform_contractor_id,
    ci.customer_id,
    ci.customer_name,
    ci.customer_country,
    ci.subsidiary_name,
    ci.currency_name,
    ci.transaction_amount,
    ci.exchange_rate,
    ci.transaction_amount_foreign,
    ci.revenue_stream_id,
    fi.created_at as admin_created_at,
    fi.status as admin_status,
    fi.transaction_currency as admin_currency,
    fi.transaction_amount as admin_amount_foreign,
    fi.contractor_id as admin_client_id,
    tl.revenue_local_currency,
    tl.revenue_usd,
--     tr.reconciliation_id,
--     tr.is_reconciled,
    case
        when ci.account_type_name = 'Accounts Receivable' then iff((fi.transaction_amount - tl.revenue_local_currency) = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_type_name = 'Bank' then iff(fi.transaction_amount = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_type_name = 'Income' then iff(tl.revenue_local_currency = abs(ci.transaction_amount), true, false)
    end as amount_check,
    iff((ci.transaction_date::date = fi.created_at::date or ci.transaction_date::date = fi.created_at::date + 1), true, false) as date_check,
    iff(ci.currency_name = fi.transaction_currency, true, false) as currency_check,
    iff(ci.deel_platform_legal_entity_id = fi.contractor_id, true, false) as contractor_id_check

from
    {{ ref('ns_transactions') }} as ci
left join {{ ref('fact_transactions') }} as ft
    on ft.transaction_id = ci.entity_id
    and ci.je_event_type = 'CARD_WITHDRAWAL_TO_ACCOUNT'
left join {{ ref('fact_cards') }} as fi
    on fi.card_transaction_id = ft.card_transaction_id
-- left join {{ ref('fact_treasury_reconciliations') }} as tr
--      on fi.card_transaction_id = tr.deel_platform_id
-- left join {{ ref('fact_treasury_transactions') }} as tt
--      on tr.reconciliation_id = tt.reconciliation_id
left join {{ ref('transactional_revenue') }} as tl
    on tl.revenue_stream_id = ci.revenue_stream_id
    and tl.card_transaction_id = fi.card_transaction_id
where
    ci.journal_type_id = 30
     and ci.deleted_at is null

