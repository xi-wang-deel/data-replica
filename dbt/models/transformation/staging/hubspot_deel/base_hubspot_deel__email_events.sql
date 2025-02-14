-- base_hubspot_deel__email_events

{{ config(
    schema = 'hubspot_deel',
    materialized = 'incremental',
    transient = false,
    unique_key = 'email_event_id',
    tags = ['daily', 'emails']
) }}

with contacts as (
    select * from {{ ref('stg_hubspot_deel__contacts') }}
),

email_campaigns as (
    select * from {{ ref('stg_hubspot_deel__email_campaigns') }}
),

emails_sents as ( 
    select * from {{ ref('stg_hubspot_deel__email_event_sent') }}
    {% if is_incremental() %}
        where created_at > dateadd('day', -1, (select max(created_at)::date from {{ this }}))
    {% endif %}
),

emails_delivered as ( 
    select * from {{ ref('stg_hubspot_deel__email_event_delivered') }}
    {% if is_incremental() %}
        where created_at > dateadd('day', -1, (select max(created_at)::date from {{ this }}))
    {% endif %}
),

emails_opened as ( 
    select * from {{ ref('stg_hubspot_deel__email_event_opened') }}
    {% if is_incremental() %}
        where created_at > dateadd('day', -1, (select max(created_at)::date from {{ this }}))
    {% endif %}
),

emails_clicked as ( 
    select * from {{ ref('stg_hubspot_deel__email_event_clicked') }}
    {% if is_incremental() %}
        where created_at > dateadd('day', -1, (select max(created_at)::date from {{ this }}))
    {% endif %}
),

emails_bounced as ( 
    select * from {{ ref('stg_hubspot_deel__email_event_bounced') }}
    {% if is_incremental() %}
        where created_at > dateadd('day', -1, (select max(created_at)::date from {{ this }}))
    {% endif %}
),

emails_unsubscribed as ( 
    select * from {{ ref('stg_hubspot_deel__email_event_unsubscribed') }}
    {% if is_incremental() %}
        where created_at > dateadd('day', -1, (select max(created_at)::date from {{ this }}))
    {% endif %}
),

emails_marked_spam as ( 
    select * from {{ ref('stg_hubspot_deel__email_event_marked_spam') }}
    {% if is_incremental() %}
        where created_at > dateadd('day', -1, (select max(created_at)::date from {{ this }}))
    {% endif %}
),

all_events as (
    select * from emails_sents

    union all

    select * from emails_delivered

    union all

    select * from emails_opened

    union all

    select * from emails_clicked

    union all

    select * from emails_bounced

    union all

    select * from emails_unsubscribed

    union all

    select * from emails_marked_spam
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.email', 'av.email_campaign_id']) }} as email_id,
        av.*,
        c.email as recipient_email_address,
        ec.email_campaign_name,
        ec.email_campaign_type,
        ec.email_subject
    from all_events as av
        left join email_campaigns as ec
            on av.email_content_id = ec.email_content_id
        left join contacts as c
            on av.recipient_id = c.hubspot_id
)

select * from final
