-- dim_floqast_reconciliations.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        template_id,
        floqast_reconciliation_id,

        -- Strings
        currency,
        period,
        tags,
        accounts,
        type,
        folder,
        gl,
        name,
        glbalance,

        signatures,
        entity,
        journalsource,
        _audit_created_by,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        _audit_created_date

        -- Semi-structured data

        -- Other

    from {{ ref('stg_api__floqast_reconciliations') }}
)

select *
from final
