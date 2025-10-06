-- int_application_survey_submissions_flattened.sql

{{
    config(
        materialized = 'table',
        schema = 'connectivity',
        tags = ['bi_daily']
    )
}}

with final as (
    select
        ss.survey_submission_id,
        ss.organization_id,
        ss.user_id,
        f.value['id']::int as survey_application_id,

        lower(f.value['name']::string) as application_name,
        ss.variant,
        ss.additional_information_submitted,

        ss.is_subscribed_to_email_list,

        ss.created_at

    from
        {{ ref('stg_deel_integrations__survey_submissions') }} as ss,
        lateral flatten(ss.apps_survey_data) as f
    qualify
        row_number()  /* 3 rows are duplicate, taking the last row */
            over (partition by ss.survey_submission_id, ss.organization_id, ss.user_id, application_name order by ss.created_at desc)
        = 1
)

select
    {{ dbt_utils.generate_surrogate_key(['survey_submission_id', 'survey_application_id', 'application_name']) }}
        as unique_key,
    *
from final
