{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["hourly", "fintech"]
) }}

select 
    date_trunc('month', paid_at) as month,
    contractor_profile_id as contractor_id,
    sum(amount_usd) as amount_usd
from 
    {{ ref('base_invoices') }}
where 
    team_id = 34784
    and status = 'paid'
    and contract_id > 0
    and is_parent_invoice = false
group by 1,2
