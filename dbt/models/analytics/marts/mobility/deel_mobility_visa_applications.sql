-- deel_mobility_visa_applications.sql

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
        va.applicant_id,
        c.company_name,
        va.status,
        va.created_at,
        va.updated_at
    from
        {{ ref("stg_deel_mobility__visa_applications") }} as va
        left join
            {{ ref("stg_deel_mobility__companies") }} as c
                on c.company_id = va.company_id
)

select *
from final
