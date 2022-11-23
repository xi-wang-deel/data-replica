{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

with last_email_per_prospect as (
    select
        pe.prospect_id,
        pe.email
    from {{ source('outreach', 'prospect_email') }} pe
    qualify row_number() over(partition by prospect_id order by _fivetran_synced desc) = 1
)
select
    'outreach-' || ml.id || '-' || pr.id as email_id,
    lep.email,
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
left join {{ source('outreach', 'prospect') }} pr
    on pr.id = ml.relationship_prospect_id
left join last_email_per_prospect lep
    on lep.prospect_id = pr.id
left join {{ ref('stg_outreach_templates') }} tl
    on tl.template_id = ml.relationship_template_id
where email_id is not null