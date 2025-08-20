-- dim_floqast_checklists.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'floqast_checklist_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        floqast_checklist_id,

        -- IDs
        entity_id,
        template_id,
        folder_id,

        -- Strings
        description,
        _audit_created_by,
        tags,
        folder_name,
        signature_status,
        entity_name,
        workflow_name,

        -- Numerics

        -- Booleans
        has_reviewer_assigned,
        has_preparer_assigned,
        has_reviewer_signature,
        has_preparer_signature,
        has_both_signature,

        -- Dates
        period_date,

        -- Timestamps
        _audit_created_date,

        -- Semi-structured data
        period_json,
        folder_json,
        signatures_json

        -- Other

    from {{ ref('int_floqast_checklists') }}
)

select *
from final
