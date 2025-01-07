-- stg_ashby_deel__jobs.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}

with final as (
    select
        -- IDs
        job_id,
        organization_id,
        author_id,
        location_id,
        team_id,
        close_job_reason_id,
        application_form_definition_id,
        imported_id,
        custom_requisition_id,
        created_from_job_id,
        application_confirmation_email_template_id,

        -- Strings
        job_title,
        job_status,
        employment_type,
        job_status_last_changed_by,
        auto_reject_process_canonical_identifier,

        -- Booleans
        confidential as is_confidential,
        is_template,

        -- Timestamps
        job_created_at,
        job_updated_at,
        closed_at,
        opened_at

    from
        {{ source('shares', 'job') }}
    group by all
)

select *
from final
