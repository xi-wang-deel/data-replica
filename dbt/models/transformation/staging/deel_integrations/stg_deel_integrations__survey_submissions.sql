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

        created_at,
        _fivetran_synced as fivetran_synced_at,

        apps as apps_survey_data
    from {{ source('deel_integrations', 'survey_submissions') }}
    where _fivetran_deleted = false
)

select *
from final
