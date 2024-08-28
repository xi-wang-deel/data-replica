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
        date as day,
        worker_profile_id as contractor_id
    from {{ ref('int_all_contracts_activity') }}
    where
        worker_profile_id is not null
        and is_active_on_date = true
        and count_total_invoices_paid_at_per_worker > 0
),


transform as (
    select

        dateadd('day', -29, dd.date) as window_start_date,
        dd.date as window_end_date,
        count(distinct dc.contractor_id) as running_30d_active_contractors
    from
        {{ ref('dim_date') }} as dd
        inner join daily_contractors as dc
            on dc.day between window_start_date and window_end_date
    where
        true
        and dd.date <= current_date
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['window_start_date', 'window_end_date','running_30d_active_contractors']) }} as unique_key,
        window_start_date,
        window_end_date,
        running_30d_active_contractors
    from transform
)

select *
from final
