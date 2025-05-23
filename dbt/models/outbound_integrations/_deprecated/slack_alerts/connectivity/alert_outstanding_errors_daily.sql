-- alert_outstanding_errors_daily.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
    enabled = false
) }}

with gp_outstanding_errors as (
    select
        count(*) as total_errors,
        sum(case when error_category = 'client preventable error' then 1 else 0 end) as client_preventable_errors,
        sum(case when error_category = 'product preventable error' then 1 else 0 end) as product_preventable_errors,
        sum(case when error_category = 'undefined error' then 1 else 0 end) as undefined_errors,
        sum(case when error_category = 'uncategorized' then 1 else 0 end) as uncategorized_errors
    from {{ ref('fact_integration_syncs_daily') }}
    where
        integration_segment = 'gp'
        and is_outstanding = true
        and sync_created_at::date = current_date - 2
),

accounting_outstanding_errors as (
    select
        count(*) as total_errors,
        sum(case when error_category = 'client preventable error' then 1 else 0 end) as client_preventable_errors,
        sum(case when error_category = 'product preventable error' then 1 else 0 end) as product_preventable_errors,
        sum(case when error_category = 'undefined error' then 1 else 0 end) as undefined_errors,
        sum(case when error_category = 'uncategorized' then 1 else 0 end) as uncategorized_errors
    from {{ ref('fact_integration_syncs_daily') }}
    where
        integration_segment = 'accounting'
        and is_outstanding = true
        and sync_created_at::date = current_date - 2
)

select -- noqa: disable=all
    '📅 Date: ' || (current_date - 2)::string || char(10) || char(10) ||
    '⚠️ GP Outstanding Errors: ' || coalesce(gp.total_errors, 0) || char(10) ||
    '- 🔹 Client Preventable: ' || coalesce(gp.client_preventable_errors, 0) || char(10) ||
    '- 🛠️ Product Preventable: ' || coalesce(gp.product_preventable_errors, 0) || char(10) ||
    '- 🕵️ Undefined: ' || coalesce(gp.undefined_errors, 0) || char(10) ||
    '- 📂 Uncategorized: ' || coalesce(gp.uncategorized_errors, 0) || char(10) || char(10) ||
    '⚠️ Accounting Outstanding Errors: ' || coalesce(ac.total_errors, 0) || char(10) ||
    '- 🔹 Client Preventable: ' || coalesce(ac.client_preventable_errors, 0) || char(10) ||
    '- 🛠️ Product Preventable: ' || coalesce(ac.product_preventable_errors, 0) || char(10) ||
    '- 🕵️ Undefined: ' || coalesce(ac.undefined_errors, 0) || char(10) ||
    '- 📂 Uncategorized: ' || coalesce(ac.uncategorized_errors, 0)
    as message
from gp_outstanding_errors gp, accounting_outstanding_errors ac
