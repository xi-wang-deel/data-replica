-- application_survey_submissions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ss.survey_submission_id', 'ss.survey_application_id', 'ss.submission_application_name']) }} as pk,
        ss.survey_submission_id,
        ss.organization_id,
        ss.user_id,
        ss.survey_application_id,  /* can be null */

        ss.variant,
        ss.submission_application_name as application_name,
        sa.category,

        sa.tier,

        ss.created_at

    from
        {{ ref('int_augmented_application_survey_submissions') }} as ss
        left join {{ ref('stg_deel_integrations__survey_applications') }} as sa
            on ss.survey_application_id = sa.survey_application_id
)

select *
from final
