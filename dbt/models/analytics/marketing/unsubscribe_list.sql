{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["hourly", "marketing"]
) }}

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
where property_hs_email_optout = true
    or property_hs_email_optout_12069887 = true
    or property_hs_email_optout_26592387 = true
    or property_hs_email_optout_29808666 = true
    or property_hs_email_optout_48988883 = true
group by 1
union
select --DR 4293
    null as email,
    'outreach' as channel,
    null::timestamp as unsubscribe_time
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
)

select
    email,
    channel,
    unsubscribe_time,
    min(unsubscribe_time) over(partition by email) as first_unsubscribe_time
from raw_union
