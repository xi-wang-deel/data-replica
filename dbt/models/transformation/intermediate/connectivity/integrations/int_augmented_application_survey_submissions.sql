-- int_augmented_application_survey_submissions.sql

{{
    config(
        materialized = 'table',
        schema = 'connectivity',
        tags = ['bi_daily']
    )
}}

with final as (
    select
    -- IDs
        ss.survey_submission_id,
        ss.organization_id,
        ss.user_id,
        f.value['id']::int as survey_application_id,

        -- Strings
        ss.variant,
        lower(f.value['name']::string) as submission_application_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        ss.created_at

    -- Semi-structured data
    from
        {{ ref('stg_deel_integrations__survey_submissions') }} as ss,
        lateral flatten(ss.apps_survey_data) as f
    qualify
        row_number()  /* 3 rows are duplicate, taking the last row */
            over (partition by ss.survey_submission_id, ss.organization_id, ss.user_id, submission_application_name order by ss.created_at desc)
        = 1
)

select *
from final
