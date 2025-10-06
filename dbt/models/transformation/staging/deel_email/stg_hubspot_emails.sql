--stg_hubspot_emails

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

with final as (
    select
        email_id,
        recipient_email_address as email_address,
        email_subject,
        email_campaign_name as campaign_name,
        email_campaign_type,
        null as email_data,
        created_at as email_created_at
    from {{ ref('base_hubspot_deel__email_events') }}
    where email_event != 'Opted Out'
    qualify row_number() over (partition by email_id order by created_at) = 1
)

select * from final
