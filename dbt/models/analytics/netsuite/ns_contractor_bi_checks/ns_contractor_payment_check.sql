-- ns_contractor_payment_check.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'netsuite',
    tags = ['netsuite', 'hourly'],
    enabled = false
) }}

-- Event 3 Payment to Contractor Services (row 103 - Event 3) & Early Withdrawal Payment to contractor ( row 329 - Event 2)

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
    ci.transaction_amount_foreign,
    fi.created_at as admin_created_at,
    fi.paid_at as admin_paid_at,
    fi.status as admin_status,
    fi.currency as admin_currency,
    fi.amount + fi.deel_fee as admin_amount_foreign,
    fi.early_payout_fee,
    fi.contractor_profile_id as admin_contractor_id,
    le.legal_entity_id as admin_le_id,
    case
        when ci.account_number = '131006' then iff(((fi.amount + coalesce(fi.adjustment,0) = abs(ci.transaction_amount_foreign)) or fi.payment_amount = abs(ci.transaction_amount_foreign)), true, false)
        when ci.account_number = '132001' then iff((fi.amount + coalesce(fi.adjustment,0) + coalesce(fi.early_payout_fee,0) = abs(ci.transaction_amount_foreign)), true, false)
        when ci.account_number = '400007' then iff(-fi.early_payout_fee = abs(ci.transaction_amount_foreign), true, false)
    end as amount_check,
    iff((ci.transaction_date::date = fi.paid_at::date or ci.transaction_date::date = fi.paid_at::date + 1), true, false) as date_check,
    iff(ci.currency_name = fi.currency, true, false) as currency_check,
    case
        when ci.account_number in ('132001', '400007') then iff(ci.deel_platform_legal_entity_id = fi.contractor_profile_id, true, false)
        when ci.account_number = '131006' then iff(ci.deel_platform_legal_entity_id = le.legal_entity_id, true, false)
    end as client_or_contractor_id_check
    --(fi.amount + coalesce(fi.adjustment,0) = abs(ci.transaction_amount_foreign)) as test,
     --(fi.amount + coalesce(fi.adjustment,0) - abs(ci.transaction_amount_foreign))  as test2,
      --(fi.amount + coalesce(fi.adjustment,0) + coalesce(fi.early_payout_fee,0) - abs(ci.transaction_amount_foreign)) as test3
from
    {{ ref('ns_transactions') }} as ci
    left join {{ ref('fact_invoices') }} as fi
        on fi.invoice_id = ci.entity_id
        and ci.je_event_type = 'INVOICE_PAID_TO_CONTRACTOR'
    left join {{ ref('stg_deel_public__legal_entities') }} as le
        on ci.deel_platform_legal_entity_id = le.legal_entity_id
        and fi.organization_id = le.organization_id
where 
    ci.journal_type_id = 20
    and ci.account_number in ('131006', '400007', '132001')
    and ci.deleted_at is null
    --and ci.je_event_type is not null
