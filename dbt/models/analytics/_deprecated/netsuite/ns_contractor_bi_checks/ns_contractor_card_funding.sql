{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"],
    enabled = false
) }}

--  Deel Card Funding Contractor  (row 334 - Event 1)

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
    fi.settlement_currency as admin_currency,
    fi.settlement_amount as admin_amount_foreign,
    fi.withdrawer_profile_id as admin_client_id,
    ft.card_transaction_id,
    tl.revenue_local_currency,
    tl.revenue_usd,
    tr.reconciliation_id,
    tr.is_reconciled,
    case
        when ci.account_type_name = 'Accounts Receivable' then iff((fi.settlement_amount + coalesce(tl.revenue_local_currency,0)) = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_type_name = 'Bank' then iff(fi.settlement_amount = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_type_name = 'Income' then iff(coalesce(tl.revenue_local_currency,0) = abs(ci.transaction_amount), true, false)
    end as amount_check,
    iff((ci.transaction_date::date = fi.created_at::date or ci.transaction_date::date = fi.created_at::date + 1), true, false) as date_check,
    iff(ci.currency_name = fi.settlement_currency, true, false) as currency_check,
    case
        when ci.journal_type_id = 31 then true
        else iff(ci.deel_platform_legal_entity_id = fi.withdrawer_profile_id, true, false)
    end as contractor_id_check

from
     {{ ref('ns_transactions') }} as ci
    left join {{ ref('fact_withdrawals') }} as fi
        on fi.withdrawal_id = ci.entity_id
        and ci.je_event_type in ('CARD_FUNDS_ADDED')
     left join {{ ref('fact_transactions') }} as ft
         on ft.transaction_id = fi.transaction_id
    left join {{ ref('transactional_revenue') }} as tl
    on tl.card_transaction_id = ft.card_transaction_id
    left join {{ ref('fact_treasury_reconciliations') }} as tr
        on fi.withdrawal_id = tr.deel_platform_id
    left join {{ ref('fact_treasury_transactions') }} as tt
        on tr.reconciliation_id = tt.reconciliation_id

where
    ci.journal_type_id = 26
    and ci.deleted_at is null