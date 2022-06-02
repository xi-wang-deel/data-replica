{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"]
) }}

--- test for Contractor Invoice  Client Payment check WIPPPPPPP
---
select 1 as v
-- select
--         ci.je_entity,
--         ci.je_event_type,
--         ci.je_id_pk,
--         ci.transaction_id as ns_transaction_id,
--         ci.entity_id,
--         ci.journal_entry_id,
--         ci.journal_type_id,
--         ci.invoice_type,
--         ci.transaction_memo,
--         ci.account_name,
--         ci.account_type_name,
--         ci.account_id,
--         ci.account_number,
--         ci.transaction_date,
--         ci.deel_platform_legal_entity_id as deel_platform_contractor_id,
--         ci.customer_id,
--         ci.customer_name,
--         ci.customer_country,
--         ci.subsidiary_name,
--         ci.currency_name,
--         ci.transaction_amount_foreign,
--         fi.created_at as admin_created_at,
--         fi.paid_at as admin_paid_at,
--         fi.status as admin_status,
--         fi.currency as admin_currency,
--         fi.amount as admin_amount_foreign,
--         fi.payment_amount as admin_payment_amount_foreign,
--         fi.contractor_profile_id as admin_contractor_id,
--         le.legal_entity_id as admin_le_id,
--         case
--             when ci.account_type_name = 'Accounts Receivable' then iff(fi.amount = abs(ci.transaction_amount_foreign), true, false)
--             when ci.account_type_name = 'Bank' then iff(fi.payment_amount  = abs(ci.transaction_amount_foreign), true, false)
--             when ci.account_type_name = 'Income' then iff( -fi.early_payout_fee = abs(ci.transaction_amount_foreign), true, false)
--         end as amount_advance_check,
--         iff((ci.transaction_date::date = fi.paid_at::date or ci.transaction_date::date = fi.paid_at::date + 1), true, false) as date_check,
--         iff(ci.currency_name = fi.currency, true, false) as currency_check,
--         case
--             when ci.account_number in ('132001', '400007') then iff(ci.deel_platform_legal_entity_id = fi.contractor_profile_id, true, false)
--             when ci.account_number = 131006 then iff(ci.deel_platform_legal_entity_id = le.legal_entity_id, true, false)
--         end as client_or_contractor_id_check
--     from
--         DEV_TRANSFORMATION.DBT_NETSUITE.ns_transactions as ci
--     left join "ANALYTICS"."DBT_POSTGRES_RDS"."FACT_INVOICES" as fi
--         on fi.INVOICE_ID = ci.entity_id
--     left join "TRANSFORMATION".DEEL_PUBLIC.LEGAL_ENTITIES_SNAPSHOT as le
--         on ci.deel_platform_legal_entity_id = le.legal_entity_id
--         and fi.organization_id = le.organization_id
--     --left join analytics.dbt_fintech.FACT_ADVANCES as fa
--     --    on fa.advance_id = rs.advance_id
--     where ci.journal_type_id = 17
--     and ci.je_event_type = 'CLIENT_PAYMENT'
--     --and ci.account_number in ('111103', '111315', '131001', '132001') and
--     and ci.JOURNAL_ENTRY_ID in ('JEINC1386641')
--     and le.DBT_VALID_TO is null