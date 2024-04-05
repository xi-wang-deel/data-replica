{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"],
    enabled = false
) }}

--------Contractor Withdraw funds from Deel Balance  (row 135 - Event 4)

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
    fi.withdrawer_profile_id as admin_contractor_id,
    tl.revenue_local_currency,
    tl.revenue_usd,
    tr.reconciliation_id,
    tr.is_reconciled,

    case
        when ci.transaction_amount_foreign = 0 then true
        when ci.account_type_name = 'Accounts Receivable' then iff((fi.transaction_amount) = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_type_name = 'Bank' then iff(fi.settlement_amount = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_type_name = 'Income' then iff(tl.revenue_local_currency = abs(ci.transaction_amount), true, false)
    end as amount_check,
    iff((ci.transaction_date::date = fi.created_at::date or ci.transaction_date::date = fi.created_at::date + 1), true, false) as date_check,
    case
        when ci.currency_name ilike '%Custom%'
        then iff(substring(ci.currency_name, position('Custom ', ci.currency_name) + 7) = fi.settlement_currency, true, false)
        else iff(ci.currency_name = fi.settlement_currency, true, false)
    end as currency_check,
    case
        when ci.account_type_name = 'Cost of Goods Sold' then true
        else iff(ci.deel_platform_legal_entity_id = fi.withdrawer_profile_id, true, false)
    end as contractor_id_check

from 
    {{ ref('ns_transactions') }} as ci
    left join {{ ref('fact_withdrawals') }} as fi
        on fi.transaction_id = ci.entity_id
        and ci.je_event_type = 'CONTRACTOR_WITHDRAWAL'
    left join {{ ref('transactional_revenue') }} as tl
        on tl.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'withdrawal'
        and tl.withdrawal_id = fi.withdrawal_id
    left join {{ ref('fact_treasury_reconciliations') }} as tr
        on fi.withdrawal_id = tr.deel_platform_id
    left join {{ ref('fact_treasury_transactions') }} as tt
        on tr.reconciliation_id = tt.reconciliation_id
where
    ci.journal_type_id = 18
    and ci.account_type_name != 'Cost of Goods Sold'
    and ci.deleted_at is null