-- alert_risky_payment.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

select -- noqa: ST06
    'high_salary_contract' as type, -- noqa: RF04
    contract_id,
    contract_oid,
    contract_type,
    contract_status,
    organization_name,
    employment_country,
    to_char(annual_rate_usd, 'FM$999,999,999') as "AMOUNT",
    admin_dash_link,
    activated_at,
    is_active_now,
    to_varchar(created_at, 'YYYY-MM-DD HH24:MI:SS')
        as "CREATED AT" -- noqa: RF05
from {{ ref('rpt_high_salary_contracts') }}
where inserted_at::date = current_date
order by 1, 2
