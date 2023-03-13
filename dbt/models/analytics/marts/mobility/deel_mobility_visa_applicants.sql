-- deel_mobility_visa_applicants.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    tags = ['hourly']
  )
}}

with final as (
    select
        va.id,
        p.profile_id,
        p.first_name,
        p.last_name,
        p.type,
        va.highest_education_level,
        va.residence_country,
        va.nationality,
        va.linked_in_url,
        va.citizenship,
        va.dependents,
        va.birth_date,
        va.created_at,
        va.updated_at
    from
        {{ ref("stg_deel_mobility__visa_applicants") }} as va
        left join
            {{ ref("stg_deel_mobility__profiles") }} as p
                on p.id = va.profile_id
)

select *
from final
