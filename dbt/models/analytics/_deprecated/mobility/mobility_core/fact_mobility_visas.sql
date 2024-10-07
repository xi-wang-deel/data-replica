-- deel_mobility_visas.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    enabled = false,
    tags = ['hourly']
  )
}}

with final as (
    select
        v.visa_id,
        v.applicant_id,
        v.type_id,
        stg_c.contract_id,
        v.status,
        vt.name as visa_type,
        v.expiration_date,
        v.is_sponsored_by_deel,
        v.created_at,
        v.updated_at
    from {{ ref('stg_deel_mobility__visas') }} as v
        left join {{ ref("stg_deel_mobility__visa_types") }} as vt
            on vt.id = v.type_id
        left join {{ ref('stg_deel_mobility__contracts') }} as cs
            on v.contract_id = cs.id
        left join {{ ref('stg_deel_public__contract') }} as stg_c
            on stg_c.contract_oid = cs.contract_oid
)

select *
from final
