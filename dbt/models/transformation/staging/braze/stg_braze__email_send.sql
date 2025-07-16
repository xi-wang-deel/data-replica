-- stg_braze__email_send

{{
  config(
    materialized = 'table',
    schema = 'braze_deel',
    tags = ['salesforce']
  )
}}

with final as (
    -- Our Braze Currents connector can sometimes push duplicate rows to our raw tables. A DISTINCT statement is needed to deduplicate.
    select distinct
        id as email_send_id,
        user_id,
        try_to_numeric(external_user_id) as external_user_id,
        coalesce(campaign_id, canvas_id) as campaign_id,
        canvas_step_api_id as canvas_step_id,
        email_address,
        time::timestamp_tz(9) as send_time
    from
        {{ source('datalake_sharing', 'users_messages_email_send_shared') }}
)

select * from final
