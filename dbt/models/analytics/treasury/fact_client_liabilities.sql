{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}
--- calculations for Treasury FX Exposure
with b as (
    select
        i.invoice_id,
        i.contractor_tx_id,
        i.amount,
        i.currency
from
        {{ active_snapshot('invoices_snapshot') }} as i
        join {{ active_snapshot('contract_snapshot') }} as c
            on i.contract_id = c.contract_id
            and c.contract_type != 'commission'
        left join {{ active_snapshot('transactions_snapshot') }} as t
            on i.contractor_profile_id = t.profile_id
            and t.item_id = i.invoice_id::text
            and t.created_at <= current_date()
            and t.transaction_type = 'pay_in'
where
        i.contract_id > 0
        and i.status = 'paid'
        and i.money_received_at <= current_date()
        and t.transaction_id is null
)

select
    b.currency,
    sum(b.amount) as amount
from b
group by b.currency
order by 1