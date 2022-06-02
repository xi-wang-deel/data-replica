{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"]
) }}

--- test for Contractor Advances RE Payment Request -- Full of Falses
---
select 1 as v
-- select
--     ci.je_entity,
--     ci.je_event_type,
--     ci.je_id_pk,
--     ci.transaction_id as ns_transaction_id,
--     ci.entity_id,
--     ci.journal_entry_id,
--     ci.journal_type_id,
--     ci.invoice_type,
--     ci.transaction_memo,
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
--     rs.created_at as admin_created_at,
--     rs.updated_at as admin_updated_at,
--     fa.status as admin_status,
--     case
--         when ci.account_number = '200104' then round((fa.advance_amount - rs.left_to_pay),2)
--         when ci.account_number = '132001' then round((fa.repayment_amount - rs.left_to_pay),2)
--         when ci.account_number = '400006' then fa.discount_amount
--     end as admin_amount_usd,
--     fa.contractor_id as admin_contractor_id,
--     fa.advance_id as admin_advance_id,
--     case
--         when ci.account_number = '200104' then iff(round((fa.advance_amount - rs.left_to_pay),2) = abs(ci.transaction_amount_foreign), true, false)
--         when ci.account_number = '132001' then iff(round((fa.repayment_amount - rs.left_to_pay),2) = abs(ci.transaction_amount_foreign), true, false)
--         when ci.account_number = '400006' then iff(fa.discount_amount = abs(ci.transaction_amount_foreign), true, false)
--     end as amount_advance_check,
--     iff((ci.transaction_date::date = rs.created_at::date or ci.transaction_date::date = rs.created_at::date + 1), true, false) as date_check,
--     iff(ci.deel_platform_legal_entity_id = fa.contractor_id, true, false) as contractor_id_check
-- from
--     {{ ref('ns_transactions') }} as ci
-- left join {{ active_snapshot('repayments_snapshot') }} as rs
--     on rs.repayment_id = ci.entity_id
-- left join {{ ref('fact_advances') }} as fa
--     on fa.advance_id = rs.advance_id
-- where ci.journal_type_id = 23
-- and ci.je_event_type = 'CONTRACTOR_ADVANCE_REPAYMENT'
-- and ci.account_number in ('132001', '200104', '400006')