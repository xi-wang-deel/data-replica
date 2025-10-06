-- stg_deel_adjustments__adjustment_compliance_issues.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}
with final as (
    select
        -- IDs
        id as adjustment_compliance_issue_id,
        adjustment_id,
        -- Strings
        "issue" as issue,
        permitted_document_types,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        flow_published_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_adjustments_stream', 'adjustment_compliance_issues') }}
    where "_meta/op" != 'd'
)

select *
from final
