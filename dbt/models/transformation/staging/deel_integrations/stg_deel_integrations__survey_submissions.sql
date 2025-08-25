-- stg_deel_integrations__survey_submissions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        id as survey_submission_id,
        organization_id,
        submitted_by as user_id,

        variant,
        {{ nullify('additional_information') }} as additional_information_submitted,

        subscribe_mailing_list as is_subscribed_to_email_list,

        created_at::timestamp as created_at,
        _record_merged_at::timestamp_tz as fivetran_synced_at,

        parse_json(apps) as apps_survey_data
    from {{ source('deel_integrations_stream', 'survey_submissions') }}
    where "_meta/op" != 'd'
)

select *
from final
