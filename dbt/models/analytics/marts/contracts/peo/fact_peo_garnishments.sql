-- fact_peo_garnishments.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'peo',
    tags = ['hourly'],
  )
}}

with final as (

    select
        -- IDs
        g.peo_garnishment_id,
        g.public_id,
        c.deel_contract_id as contract_id,
        g.peo_contract_id,
        g.peo_file_id,
        g.deel_requested_profile_id,
        g.organization_id,

        -- Strings
        g.name,
        g.reject_reason,
        g.status,

        -- Timestamps
        g.rejected_at,
        g.requested_at,
        g.activated_at,
        g.settled_at,
        g.created_at,
        g.updated_at

    from {{ ref('stg_deel_peo__peo_garnishments') }} as g
        left join {{ ref('stg_deel_peo__peo_contracts') }} as c
            on g.peo_contract_id = c.id

)

select *
from final
