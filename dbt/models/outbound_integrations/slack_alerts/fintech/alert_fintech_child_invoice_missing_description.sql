-- alert_fintech_child_invoice_missing_description

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}


select invoice_id
from {{ ref('dim_child_invoices') }}
where
    contract_id = -217
    and description ilike '%REC%'
    and date(created_at) = current_date() - 1
