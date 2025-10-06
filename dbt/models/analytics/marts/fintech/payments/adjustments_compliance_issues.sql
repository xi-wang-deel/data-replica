-- adjustments_compliance_issues.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        adjustment_compliance_issue_id,
        adjustment_id,
        -- Strings
        issue,
        permitted_document_types,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ ref('stg_deel_adjustments__adjustment_compliance_issues') }}
)

select *
from final
