-- int_augmented_application_survey_submissions.sql

{{
    config(
        materialized = 'table',
        schema = 'deel_integrations',
        tags = ['bi_daily']
    )
}}

select
    -- IDs
    ss.survey_submission_id,
    ss.organization_id,
    ss.user_id,
    f.value['id']::int as submission_application_id,

    -- Strings
    ss.variant,
    f.value['name']::text as submission_application_name,

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    ss.created_at

    -- Semi-structured data
from
    {{ ref('stg_deel_integrations__survey_submissions') }} as ss,
    lateral flatten(apps_survey_data) f
