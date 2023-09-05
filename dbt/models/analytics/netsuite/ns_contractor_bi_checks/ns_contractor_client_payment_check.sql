{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"],
    enabled = false
) }}

-- test for Contractor Invoice  Client Payment (row 39 - event 2)

with revenue_grouping_by_stream as (
    select
        tl.revenue_stream_id,
        tl.parent_invoice_id,
        sum(tl.revenue_local_currency) as revenue_local_currency,
        sum(tl.revenue_usd) as revenue_usd
    from
        {{ ref('transactional_revenue') }} as tl
    group by 1, 2
),

revenue_grouping_by_invoice as (
    select
        tl.parent_invoice_id,
        sum(tl.revenue_local_currency) as revenue_local_currency,
        sum(tl.revenue_usd) as revenue_usd
    from
        {{ ref('transactional_revenue') }} as tl
    group by 1
)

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
    ci.deel_platform_legal_entity_id as deel_platform_client_id,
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
    fi.paid_at as admin_paid_at,
    fi.status as admin_status,
    fi.currency as admin_currency,
    fi.amount as admin_amount_foreign,
    fi.payment_amount as admin_payment_amount_foreign,
    fi.client_profile_id as admin_client_id,
    tl.revenue_local_currency,
    tl.revenue_usd,
    tli.revenue_local_currency as grouped_revenue_local_currency,
    tli.revenue_usd as grouped_revenue_usd,
    case
        when ci.account_type_name = 'Accounts Receivable' then iff(round((fi.payment_amount - tli.revenue_local_currency),2) = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_type_name = 'Bank' then iff(fi.payment_amount = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_type_name = 'Income' then iff(tl.revenue_local_currency = abs(ci.transaction_amount_foreign), true, false)
    end as amount_check,
    iff((ci.transaction_date::date = fi.paid_at::date or ci.transaction_date::date = fi.paid_at::date + 1), true, false) as date_check,
    iff(ci.currency_name = fi.currency, true, false) as currency_check,
    iff(ci.deel_platform_legal_entity_id = fi.client_profile_id, true, false) as client_or_le_id_check,
    tr.reconciliation_id,
    tr.is_reconciled
from
    {{ ref('ns_transactions') }} as ci
    left join {{ ref('fact_invoices') }} as fi
        on fi.invoice_id = ci.entity_id
        and ci.je_event_type = 'CLIENT_PAYMENT'
    left join revenue_grouping_by_invoice as tli
        on tli.parent_invoice_id = ci.entity_id
        and ci.entity_name = 'invoice'
    left join revenue_grouping_by_stream as tl
        on tl.revenue_stream_id = ci.revenue_stream_id
        and tl.parent_invoice_id = ci.entity_id
        and ci.entity_name = 'invoice'
    left join {{ ref('fact_treasury_reconciliations') }} as tr
        on fi.invoice_id = tr.deel_platform_id
    left join {{ ref('fact_treasury_transactions') }} as tt
        on tr.reconciliation_id = tt.reconciliation_id
where
    ci.journal_type_id = 17
    and ci.deleted_at is null
