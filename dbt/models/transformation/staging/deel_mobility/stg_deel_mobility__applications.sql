-- stg_deel_mobility__applications.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as visa_application_id,
        null::varchar as visa_type_id,
        agent_id,
        null::varchar as jira_issue_id,
        visa_immigration_assessment_id,

        -- Strings
        status,
        jira_issue_url,

        -- Numerics

        -- Booleans

        is_active,
        "_meta/op" = 'd' as _fivetran_deleted,
        -- Dates

        expected_completion_date,
        -- Timestamps

        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'applications') }}
    where
        "_meta/op" != 'd'
)

select *
from final
