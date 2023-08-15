-- running_30d_active_contractors.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily']
  )
}}

with daily_contractors as (
    select distinct
        fca.day,
        fca.contractor_id
    from {{ ref('fact_contractor_activity') }} as fca
    where
        true
        and fca.count_total_invoices_paid_at > 0
),

final as (
    select
        dateadd('day', -30, dd.date) as window_start_date,
        dd.date as window_end_date,
        count(distinct dc.contractor_id) as running_30d_active_contractors
    from
        {{ ref('dim_date') }} as dd
        inner join daily_contractors as dc
            on dc.day >= window_start_date and dc.day < window_end_date
    where
        true
        and dd.date <= current_date
    group by 1, 2
)

select *
from final