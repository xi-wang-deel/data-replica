-- fact_application_survey_submissions.sql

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
        submissions.unique_key,
        submissions.survey_submission_id,
        submissions.organization_id,
        submissions.user_id,
        submissions.survey_application_id,  /* can be null */

        submissions.application_name,
        submissions.variant,
        submissions.additional_information_submitted,
        apps.application_category,
        apps.application_tier,

        submissions.is_subscribed_to_email_list,

        submissions.created_at

    from
        {{ ref('int_application_survey_submissions_flattened') }} as submissions
        left join {{ ref('stg_deel_integrations__survey_applications') }} as apps
            on submissions.survey_application_id = apps.survey_application_id
)

select *
from final
