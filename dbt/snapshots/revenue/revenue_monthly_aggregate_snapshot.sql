-- revenue_monthly_aggregate_snapshot

{% snapshot revenue_monthly_aggregate_snapshot %} -- noqa

{{ config(
    target_schema = 'revenue',
    strategy = 'check',
    unique_key = 'unique_key',
    check_cols = 'all',
    tags = ['daily']
  )
}}

with final as (
    select
        date_trunc(month, revenue_date) as month,
        new_revenue_stream as revenue_stream,
        sum(revenue_in_usd) as revenue_in_usd
    from {{ ref('fact_revenues') }}
    where month > '2023-01-01'

    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['month', 'revenue_stream']) }} as unique_key,
    *
from final

{% endsnapshot %}