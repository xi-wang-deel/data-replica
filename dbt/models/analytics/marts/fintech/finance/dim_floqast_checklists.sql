-- dim_floqast_checklists.sql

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
        -- Primary Key

        -- IDs
        floqast_checklist_id,
        entity_id,
        template_id,

        -- Strings
        description,
        period,
        _audit_created_by,
        signatures,
        tags,
        folder,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _audit_created_date

        -- Semi-structured data

        -- Other

    from {{ ref('stg_api__floqast_checklists') }}
)

select *
from final
