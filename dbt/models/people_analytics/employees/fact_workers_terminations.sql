-- fact_workers_terminations.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key (['team_member_full_name', 'termination_date'] ) }} as unique_key,
        worker_id,
        team_member_full_name,
        work_email,
        termination_date,
        status,
        case
            when summary ilike 'termination%' or summary ilike '%invol%' then 'Involuntary'
            when summary ilike 'resignation%' or summary ilike '%vol%' then 'Voluntary'
        end as termination_type,
        case
            when summary ilike '%fte%' then 'fte'
            when summary ilike '%contractor%' or summary ilike '%ic%' then 'contractor'
        end as type

    from {{ ref('stg_deel__tr_tickets') }}
    where status != 'Cancel'
    qualify row_number() over (partition by team_member_full_name, worker_id, termination_date order by worker_id) = 1
)

select *
from final
