{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"]
) }}

--- test for Contractor Invoice Creation to Client & Payment to Contractor & EOR
---
select *
from {{ this }}
-- select
--     ci.je_entity,
--     ci.je_event_type,
--     ci.je_id_pk,
--     ci.transaction_id as ns_transaction_id,
--     ci.entity_id,
--     ci.journal_entry_id,
--     ci.journal_type_id,
--     ci.invoice_type,
--     ci.account_name,
--     ci.account_type_name,
--     ci.account_id,
--     ci.account_number,
--     ci.transaction_date,
--     ci.deel_platform_legal_entity_id,
--     ci.customer_id,
--     ci.customer_name,
--     ci.customer_country,
--     ci.subsidiary_name,
--     ci.currency_name,
--     ci.transaction_amount_foreign,
--     fi.created_at as admin_created_at,
--     fi.updated_at as admin_updated_at,
--     fi.type as admin_type,
--     fi.payment_method as admin_payment_method,
--     fi.status as admin_status,
--     le.name as admin_legal_entity_name,
--     os.organization_id as admin_organization_id,
--     os.name as admin_organization_name,
--     fi.amount_usd as admin_amount_usd,
--     fi.currency as admin_currency,
--     fi.amount + fi.deel_fee as admin_amount_foreign,
--     iff(fi.amount + fi.deel_fee + fi.adjustment = abs(ci.transaction_amount_foreign), true, false) as amount_invoice_check,--fi.amount + fi.deel_fee
--     iff((ci.transaction_date::date = fi.created_at::date or ci.transaction_date::date = fi.created_at::date + 1), true, false) as date_check,
--     iff(ci.currency_name = fi.currency, true, false) as currency_check,
--     iff(ci.customer_name::string = rtrim(le.name, ' ')::string, true, false) as customer_check
-- from
--     {{ ref('ns_transactions') }} as ci
-- left join
--     {{ ref('fact_invoices') }} as fi
--     on fi.invoice_id = ci.entity_id
-- left join
--     {{ active_snapshot('teams_snapshot') }} as ts
--     on fi.team_id = ts.team_id
-- left join
--     {{ active_snapshot('legal_entities_snapshot') }} as le
--     on ci.deel_platform_legal_entity_id = le.legal_entity_id
-- left join
--     {{ active_snapshot('organizations_snapshot') }} as os
--     on le.organization_id = os.organization_id
--     and os.organization_id = ts.organization_id
-- where ci.journal_type_id = 15
-- and ci.invoice_type = 'Contractor'
-- --and ci.journal_entry_id ilike '%jeinc%'
-- and ci.account_number in ('131001', '131006')