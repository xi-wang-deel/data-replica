-- stg_compensation_management_public_stream__comp_cycles

{{
  config(
    materialized = 'view',
    schema = 'compensation_management_public_stream',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id,

        -- IDs
        author_id,
        organization_id,

        -- Strings
        name,
        csv_export,
        "_meta/op" as meta,

        -- Numerics

        -- Booleans
        allow_salary_merit,
        is_published,
        allow_managers_to_edit_performance_scores,
        is_view_only,
        allow_salary_market,

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        flow_document,

        -- Other
        ended_at,
        start_date,
        end_date,
        updated_at,
        flow_published_at,
        created_at,
        close_date

    from {{ source('compensation_management_public_stream', 'comp_cycles') }}
)

select *
from final
