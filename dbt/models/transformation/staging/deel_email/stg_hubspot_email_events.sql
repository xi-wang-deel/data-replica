-- stg_hubspot_email_events.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

select distinct
    {{ dbt_utils.generate_surrogate_key(['recipient', 'email_campaign_id']) }} as email_id,
    ev.id as event_id,
    ev.created as event_created_at,
    ev.type as event_type,
    ev.recipient,
    last_value(c.id) over (partition by c.property_email order by c.property_createdate asc) as lastest_hubspot_id,
    ev.portal_id,
    ev.app_id,
    ev.filtered_event,
    ev.email_campaign_id,
    ev.sent_by_id,
    ev.sent_by_created,
    ev._fivetran_synced

from {{ source('hubspot', 'email_event') }} as ev
    left join {{ source('hubspot', 'contact') }} as c
        on ev.recipient = c.property_email
where ev.type not in ('STATUSCHANGE', 'SUPPRESSED', 'DROPPED')
