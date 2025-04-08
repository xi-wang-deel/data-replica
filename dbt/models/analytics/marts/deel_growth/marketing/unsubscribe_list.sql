-- unsubscribe_list

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
) }}

with raw_union as (
    select
        recipient_email_address as email,
        'sendgrid' as channel,
        min(created_at)::timestamp as unsubscribe_time
    from {{ ref('stg_deel_email__sendgrid_email_events') }}
    where email_event in ('Opted Out', 'Marked Spam')
    group by 1

    union

    select
        email,
        'hubspot' as channel,
        min(last_modified_at)::timestamp as unsubscribe_time
    from {{ ref('stg_hubspot_deel__contacts') }}
    where has_opted_out = true
    group by 1

    union

    select
        pe.prospect_email as email,
        'outreach' as channel,
        min(p.prospect_opted_out_at)::timestamp as unsubscribe_time
    from {{ ref('stg_outreach_prospects') }} as p
        left join {{ ref('stg_outreach_prospect_email') }} as pe
            on p.outreach_prospect_id = pe.prospect_id
    where p.has_prospect_opted_out = true
    group by 1
    union
    select --DR 4294
        null as email,
        'vitally' as channel,
        null::timestamp as unsubscribe_time
    union
    select --DR 4295
        null as email,
        'amplemarket' as channel,
        null::timestamp as unsubscribe_time
    union
    select
        email,
        'salesforce' as channel,
        lead_created_at::timestamp as unsubscribe_time -- we do not know when the user opted out, but using the time when lead was created
    from {{ ref('stg_salesforce_deel__leads') }}
    where is_do_not_contact or has_opted_out_of_email
    union
    select
        email,
        'salesforce' as channel,
        contact_created_at::timestamp as unsubscribe_time -- we do not know when the user opted out, but using the contact when lead was created
    from {{ ref('stg_salesforce_deel__contacts') }}
    where is_do_not_contact or has_opted_out_of_email
    union
    select
        email,
        'salesforce' as channel,
        contact_created_at::timestamp as unsubscribe_time -- we do not know when the user opted out, but using the contact when lead was created
    from {{ ref('stg_salesforce_deel__contacts') }}
    where is_do_not_contact or has_opted_out_of_email
    union
    select --https://letsdeel.atlassian.net/browse/DTSD-864
        email,
        'default_klarna' as channel,
        created_at::timestamp as unsubscribe_time
    from {{ ref('dim_user') }}
    where email ilike '%@klarna%'
    union
    select
        email,
        'default_simpliigence' as channel,
        created_at::timestamp as unsubscribe_time
    from {{ ref('dim_user') }}
    where email ilike '%@simpliigence%'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['email', 'channel', 'unsubscribe_time']) }} as unique_key,
        email,
        channel,
        unsubscribe_time,
        min(unsubscribe_time) over (partition by email) as first_unsubscribe_time
    from raw_union
)

select * from final
