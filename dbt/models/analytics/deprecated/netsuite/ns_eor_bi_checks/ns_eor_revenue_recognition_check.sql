-- ns_eor_revenue_recognition_check.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'netsuite',
    tags = ['netsuite', 'hourly'],
    enabled = false
) }}

--  EOR Revenue recognition in the subsidiary - (row 44 - event 2)

select
    ci.je_event_type,
    ci.transaction_id,
    ci.entity_id,
    ci.entity_name,
    ci.journal_entry_id,
    ci.journal_type_id,
    ci.invoice_type,
    ci.transaction_memo,
    ci.account_name,
    ci.account_type_name,
    ci.account_id,
    ci.account_number,
    ci.transaction_date,
    ci.deel_platform_legal_entity_id,
    ci.customer_id,
    ci.customer_name,
    ci.customer_country,
    ci.subsidiary_name,
    ci.currency_name,
    ci.transaction_amount_foreign,
    ci.transaction_amount,
    fi.created_at as admin_created_at,
    fi.updated_at as admin_updated_at,
    fi.issued_at as admin_issued_at,
    fi.type as admin_type,
    fi.payment_method as admin_payment_method,
    fi.status as admin_status,
    le.name as admin_legal_entity_name,
    os.organization_id as admin_organization_id,
    os.name as admin_organization_name,
    fi.amount_usd as admin_amount_usd,
    fi.currency as admin_currency,
    fi.amount + fi.deel_fee as admin_amount_foreign,
    fi.employer_cost,
    fi.work,
    tl.revenue_local_currency,
    tl.revenue_usd,
    case
        when ci.account_name = 'Client Recevibales - EOR Clearing' then iff(fi.amount + fi.deel_fee + fi.adjustment = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_name = 'EOR Revenue salary components' then iff(fi.employer_cost + fi.work = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_name = 'EOR SaaS fee' then iff(tl.revenue_local_currency = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_name = 'EOR Revenues Grid' and ci.transaction_memo = '401(k)' then iff(fi.pension = abs(ci.transaction_amount_foreign), true, false)
        when ci.account_name = 'EOR Revenues Grid' and ci.transaction_memo = 'Health Insurance Fee' then iff(fi.health_insurance_fee = abs(ci.transaction_amount_foreign), true, false)
        --when ci.account_name = 'Client Deposits Clients' then iff(tl.revenue_local_currency = abs(ci.transaction_amount_foreign), true, false)
        --when ci.account_name = 'EOR SaaS fee (Partner and Affiliats)' then iff(tl.revenue_local_currency = abs(ci.transaction_amount_foreign), true, false)
    end as amount_invoice_check,
    iff((ci.transaction_date::date = fi.issued_at::date or ci.transaction_date::date = fi.issued_at::date + 1), true, false) as date_check,
    iff(ci.currency_name = fi.currency, true, false) as currency_check,
    iff(ci.customer_name::string = rtrim(le.name, ' ')::string, true, false) as customer_check
from
    {{ ref('ns_transactions') }} as ci
    left join {{ ref('fact_invoices') }} as fi
        on fi.invoice_id = ci.entity_id
    left join {{ ref('stg_deel_public__teams') }} as ts
        on fi.team_id = ts.team_id
    left join {{ ref('stg_deel_public__legal_entities') }} as le
        on ci.deel_platform_legal_entity_id = le.legal_entity_id
    left join {{ ref('stg_deel_public__organizations') }} as os
        on le.organization_id = os.organization_id
        and os.organization_id = ts.organization_id
    left join {{ ref('transactional_revenue') }} as tl
        on tl.revenue_stream_id = ci.revenue_stream_id
        and ci.entity_name = 'invoice'
        and tl.invoice_id = ci.entity_id
where
    ci.journal_type_id = 33
    and ci.invoice_type in ('EOR', 'EOR Deposit')
    --and ci.account_number in ('131003', '400003', '400030')
    and ci.deleted_at is null
