{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["hourly", "fintech"]
) }}

select 
    date_trunc('month', paid_at) as month,
    contractor_profile_id as contractor_id,
    sum(amount / coalesce(currency_rates['rates'][currency],1)::numeric(38,8)) as amount_usd
from 
    {{ active_snapshot('invoices_snapshot') }}
where 
    team_id = 34784
    and status = 'paid'
    and contract_id > 0
    and root_invoice_id is not null
group by 1,2
