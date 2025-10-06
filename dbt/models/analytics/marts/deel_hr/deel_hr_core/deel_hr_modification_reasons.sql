-- deel_hr_modification_reasons

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'daily']
    )
}}

with final as (
    select
        -- Primary Key
        modification_reason_id,

        -- IDs
        modification_reason_oid,
        organization_id,

        -- Strings
        modification_reason_description,
        modification_reason,

        -- Numerics
        modified_by,

        -- Booleans

        -- Dates

        -- Timestamps
        modified_at,
        deleted_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_hr__modification_reasons') }}
)

select *
from final
