-- running_30d_active_clients.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily']
  )
}}

with daily_clients as (
    select distinct
        aca.date as day,
        client_profile_id as client_id
    from {{ ref('all_contracts_activity') }} as aca
    where client_profile_id is not null
),


final as (
    select
        dateadd('day', -29, dd.date) as window_start_date,
        dd.date as window_end_date,
        count(distinct dc.client_id) as running_30d_active_clients
    from
        {{ ref('dim_date') }} as dd
        inner join daily_clients as dc
            on dc.day between window_start_date and window_end_date
    where
        true
        and dd.date <= current_date
    group by 1, 2
)

select *
from final
