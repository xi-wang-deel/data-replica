{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["fintech"]
)}}

select 
    date_trunc('month', paid_at) as month,
    contractor_id,
    sum(amount / coalesce(rates['rates'][currency],1)::numeric(38,8)) as amount_usd
from 
    {{ ref('public_invoices') }}
where 
    team_id = 34784
    and status = 'paid'
    and contract_id > 0
    and root_invoice_id is not null
group by 1,2
