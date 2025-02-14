-- int_email_events

{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    transient = false,
    unique_key = 'email_event_id',
    tags = ['salesforce']
) }}

with sendgrid_raw_email_events as (
    select *
    from {{ ref('stg_deel_email__sendgrid_email_events') }}
    {% if is_incremental() %}
        where created_at >= dateadd('day', -1, (select max(created_at)::date from {{ this }}))
    {% endif %}
),

hubspot_raw_email_events as (
    select *
    from {{ ref('base_hubspot_deel__email_events') }}
    {% if is_incremental() %}
        where created_at > dateadd('day', -1, (select max(created_at)::date from {{ this }}))
    {% endif %}
),

sendgrid_email_events as (
    select
        'sendgrid' as source,
        email_event_id,
        email_campaign_id,
        email_chain_id,
        recipient_email_address,
        email_event,
        min(created_at) as created_at
    from sendgrid_raw_email_events
    group by all
),

hubspot_email_events as (
    select
        'hubspot' as source,
        email_event_id,
        email_campaign_id,
        email_chain_id,
        recipient_email_address,
        email_event,
        min(created_at) as created_at
    from hubspot_raw_email_events
    group by all
),

final as (
    select * from sendgrid_email_events
    union
    select * from hubspot_email_events
)

select * from final
