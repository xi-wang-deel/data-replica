-- application_survey_submissions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- IDs
        ss.survey_submission_id,
        ss.organization_id,
        ss.user_id,
        ss.submission_application_id,

        -- Strings
        ss.variant,
        coalesce(lower(sa.name), lower(ss.submission_application_name)) as application_name,
        sa.category,

        -- Numerics
        sa.tier,

        -- Booleans

        -- Dates

        -- Timestamps
        ss.created_at

        -- Semi-structured data
    from
        {{ ref('int_augmented_application_survey_submissions') }} as ss
        left join {{ ref('stg_deel_integrations__survey_applications') }} as sa
            on ss.submission_application_id = sa.survey_application_id

)

select
    {{ dbt_utils.generate_surrogate_key(['survey_submission_id', 'submission_application_id', 'application_name']) }} as pk,
    *
from final
