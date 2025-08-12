-- dim_floqast_signatures.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'signature_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        signature_id,

        -- IDs
        floqast_checklist_id,
        floqast_reconciliation_id,
        assigned_to,
        signed_by,

        -- Strings
        source,
        assigned_group,

        -- Numerics

        -- Booleans

        -- Dates
        due_date,
        signed_date,

        -- Timestamps

        -- Semi-structured data
        assigned_to_user,
        meta_data,
        json

        -- Other

    from {{ ref('int_floqast_signatures') }}
)

select *
from final