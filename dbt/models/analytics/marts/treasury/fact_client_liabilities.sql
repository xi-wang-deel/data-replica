{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}
--- calculations for Treasury FX Exposure
with invoices as (
    select
        i.invoice_id,
        i.contractor_tx_id,
        i.amount,
        i.currency
from
        {{ ref('base_invoices') }} as i
    inner join {{ ref('stg_deel_treasury__contracts') }} as c
        on i.contract_id = c.contract_id
        and c.contract_type != 'commission'
    left join {{ ref('stg_deel_public__transactions') }} as t
        on i.contractor_profile_id = t.profile_id
        and t.item_id = i.invoice_id::text
        and t.created_at <= current_date()
        and t.transaction_type = 'pay_in'
        and t.deleted_at is null
where
    i.contract_id > 0
    and i.is_paid = true
    and i.money_received_at <= current_date()
    and t.transaction_id is null
)

select
    -- IDs

    -- Strings

    -- Numerics
    i.currency,
    sum(i.amount) as amount
    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data

from invoices as i
group by i.currency
order by 1