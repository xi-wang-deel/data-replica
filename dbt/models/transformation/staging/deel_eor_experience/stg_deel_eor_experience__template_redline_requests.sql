-- stg_deel_eor_experience__template_redline_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as template_redline_request_id,
        creator_organization_id,
        creator_profile_id,
        cancelled_by_profile_id,
        template_to_refine_id,
        refined_template_id,
        refined_document_google_drive_id,

        -- Strings
        comments_from_deel,
        rejection_reason,
        jira_issue_id as jira_issue_key,
        current_step,
        status,

        -- Booleans
        confirmed_completed as is_completed,
        should_pause_em,

        -- Timestamps
        resolution_date::timestamp_tz as resolution_at,
        -- removed from source
        null::timestamp_tz as confirmed_completed_at,
        cancellation_date::timestamp_tz as cancellation_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from
        {{ source('deel_eor_experience_stream', 'template_redline_requests') }}

    where
        "_meta/op" != 'd'
)

select *
from final
