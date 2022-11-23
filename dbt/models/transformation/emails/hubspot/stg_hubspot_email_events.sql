{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

select
    {{ dbt_utils.surrogate_key(['recipient', 'email_campaign_id']) }} as email_id,
    ev.id as event_id,
    ev.created as event_created_at,
    ev.type as event_type,
    ev.recipient,
    ev.portal_id,
    ev.app_id,
    ev.filtered_event,
    ev.email_campaign_id,
    ev.sent_by_id,
    ev.sent_by_created,
    ev._fivetran_synced

from {{ source('hubspot', 'email_event') }} ev
where ev.type not in ('STATUSCHANGE', 'SUPPRESSED', 'DROPPED')