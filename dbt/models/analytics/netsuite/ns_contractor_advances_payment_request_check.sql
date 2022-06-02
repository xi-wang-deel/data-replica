{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"]
) }}

select 1 as v
--- test for Contractor Advances Payment Request
---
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
--     ci.deel_platform_legal_entity_id as deel_platform_contractor_id,
--     ci.customer_id,
--     ci.customer_name,
--     ci.customer_country,
--     ci.subsidiary_name,
--     ci.currency_name,
--     ci.transaction_amount_foreign,
--     fa.created_at as admin_created_at,
--     fa.updated_at as admin_updated_at,
--     fa.status as admin_status,
--     fa.advance_amount as admin_amount_usd,
--     fa.contractor_id as admin_contractor_id,
--     iff(fa.advance_amount = abs(ci.transaction_amount_foreign), true, false) as amount_advance_check,
--     iff((ci.transaction_date::date = fa.created_at::date or ci.transaction_date::date = fa.created_at::date + 1), true, false) as date_check,
--     iff(ci.deel_platform_legal_entity_id = fa.contractor_id, true, false) as contractor_id_check
-- from
--     {{ ref('ns_transactions') }} as ci
-- left join
--     {{ ref('fact_advances') }} as fa
--     on fa.advance_id = ci.entity_id
-- where ci.journal_type_id = 22
-- and ci.je_event_type = 'CONTRACTOR_ADVANCE'
-- and ci.account_number in ('132001', '200104')