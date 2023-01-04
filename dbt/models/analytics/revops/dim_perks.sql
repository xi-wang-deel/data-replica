{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revops',
    tags = ['hourly', 'revenue']
) }}

with final as (
    select distinct
        e.global_parameter_profile_id as profile_id,
        e.parameter_perk_company_name as perk_company_name,
        concat(p.first_name, ' ', p.last_name) as name,
        p.job_title,
        p.email,
        e.event_timestamp as event_at
    from
        {{ ref('events') }} as e
        left join {{ ref('dim_profile') }} as p
            on e.global_parameter_profile_id = p.profile_id
    where
        e.event_name = 'app - click - apps & perks - get perk'
        and e.global_parameter_env = 'prod'
        and e.global_parameter_deel_internal = 'false'
    order by 1
)

select *
from final
