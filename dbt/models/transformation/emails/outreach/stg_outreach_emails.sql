{{ config(
    materialized = "table",
    schema = "emails",
    tags = ["daily", "emails"]
) }}

select
    'outreach-' || ml.id as email_id,
    ml.mailbox_address,
    ml.state,
    ml.subject,

    ml.created_at,
    ml.scheduled_at,
    ml.delivered_at,
    ml.opened_at,
    ml.open_count,
    ml.bounced_at,
    ml.clicked_at,
    ml.click_count,
    ml.replied_at,

    tl.name as template_name

from {{ source('outreach', 'mailing') }} ml
left join {{ ref('stg_outreach_templates') }} tl
    on tl.template_id = ml.relationship_template_id
