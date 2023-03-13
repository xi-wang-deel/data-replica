-- deel_mobility_visas.sql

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
        v.id,
        v.applicant_id,
        v.type_id,
        vt.name as visa_type,
        v.expiration_date,
        v.created_at,
        v.updated_at
    from
        {{ ref("stg_deel_mobility__visas") }} as v
        left join
            {{ ref("stg_deel_mobility__visa_types") }} as vt
                on vt.id = v.type_id
)

select *
from final
