-- fact_revenues_daily_snapshot.sql

{% snapshot fact_revenues_daily_snapshot %} -- noqa

{{ config(
    target_schema = 'revenue',
    strategy = 'check',
    unique_key = 'revenue_key',
    check_cols = 'all',
    tags = ['daily'],
    post_hook = ['delete from {{this}} where revenue_date >= dateadd(day, -120, current_date)']

  )
}}

select
    *
from {{ ref('fact_revenues') }}
where revenue_date >= dateadd(day, -120, current_date)

{% endsnapshot %}