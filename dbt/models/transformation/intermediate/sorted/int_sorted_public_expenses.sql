{{
  config(
    materialized = 'table',
    schema = 'sorted_public',
    tags = ['sorted', 'hourly']
  )
}}


with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

final as (
    select
    -- IDs
    e.expense_id,
    e.business_id,
    e.recurring_activity_id,

    -- Strings
    e.description,
    e.supplier_country_code,
    e.category,
    e.currency,

    -- Numerics
    e.vat,
    e.total_amount,
    iff(e.currency = 'USD', 1, c.fx_rate)::numeric(38, 8) as conversion_rate_total_amount,
    round(e.total_amount / conversion_rate_total_amount, 2) as total_amount_usd,

    -- Timestamps
    e.expense_date,
    e.created_at,
    e.updated_at

    from {{ ref('stg_sorted_public__expenses') }} as e
    left join conversion as c
        on e.currency = c.to_currency
        and coalesce(e.expense_date, e.created_at)::date = c.conversion_date
)

select *
from final