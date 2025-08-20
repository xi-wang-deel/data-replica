-- dim_floqast_reconciliations.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'floqast_reconciliation_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        floqast_reconciliation_id,
        template_id,
        folder_id,

        -- Strings
        name,
        currency_code,
        tags,
        accounts,
        type,
        folder_name,
        entity_name,
        workflow_name,
         journal_source,
        _audit_created_by,
        signature_status,

        -- Numerics
        gl_balance,

        -- Booleans
        has_reviewer_assigned,
        has_preparer_assigned,
        has_reviewer_signature,
        has_preparer_signature,
        has_both_signature,

        -- Dates
        period_date,

        -- Timestamps
        updated_at,
        _audit_created_date,

        -- Semi-structured data
        currency_json,
        period_json,
        folder_json,
        gl_json,
        signatures_json,
        entity_json

        -- Other

    from {{ ref('int_floqast_reconciliations') }}
)

select *
from final
