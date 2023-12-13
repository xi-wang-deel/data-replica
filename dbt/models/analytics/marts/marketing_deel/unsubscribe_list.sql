{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
) }}

{% set hubspot_contact_columns = dbt_utils.get_filtered_columns_in_relation(from=source('hubspot','contact')) %}

with raw_union as (
    select
        email,
        'sendgrid' as channel,
        min(timestamp)::timestamp as unsubscribe_time
    from --raw.sendgrid.event
        {{ source('sendgrid','event') }}
    where event in ('group_unsubscribe', 'unsubscribe', 'spamreport')
    group by 1
    union
    select
        property_email as email,
        'hubspot' as channel,
        min(property_lastmodifieddate)::timestamp as unsubscribe_time
    from --raw.hubspot.contact
        {{ source('hubspot','contact') }}
    where
        false
        {% for column in hubspot_contact_columns %}
            {% if column.startswith('PROPERTY_HS_EMAIL_OPTOUT') %}
                or {{ column }} = true
            {% endif %}
        {% endfor %}

    group by 1
    union
    select
        pe.email,
        'outreach' as channel,
        min(p.opted_out_at)::timestamp as unsubscribe_time
    from --raw.outreach.prospect p
        {{ source('outreach','prospect') }} as p
        left join --raw.outreach.prospect_email pe
            {{ source('outreach','prospect_email') }} as pe
            on p.id = pe.prospect_id
    where p.opted_out = true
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
)

select
    email,
    channel,
    unsubscribe_time,
    min(unsubscribe_time) over (partition by email) as first_unsubscribe_time
from raw_union
