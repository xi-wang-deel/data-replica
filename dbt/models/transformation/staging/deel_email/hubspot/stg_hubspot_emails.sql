--stg_hubspot_emails.sql

{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

with final as (
    select
        ev.email_id,
        ev.recipient as email_address,
        cp.subject as email_subject,
        cp.campaign_name,
        cp.type,
        null as email_data,
        min(ev.event_created_at) as email_created_at

    from {{ ref('stg_hubspot_email_events') }} as ev
        left join {{ ref('stg_hubspot_email_campaigns') }} as cp
            on ev.email_campaign_id = cp.campaign_id
    group by 1, 2, 3, 4, 5, 6
    qualify row_number() over (partition by ev.email_id order by email_created_at) = 1
)

select * from final
