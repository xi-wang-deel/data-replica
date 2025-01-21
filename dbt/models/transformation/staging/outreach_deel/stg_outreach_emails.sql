--stg_outreach_emails.sql

{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

with last_email_per_prospect as (
    select
        pe.prospect_id,
        pe.email,
        pe._fivetran_synced
    from {{ source('outreach', 'prospect_email') }} as pe
    qualify row_number() over (partition by pe.prospect_id order by pe._fivetran_synced desc) = 1
),

final as (
    select
        'outreach-' || ml.id || '-' || pr.id as email_id,
        ml.relationship_mailbox_id,
        lep.email,
        ml.state,
        ml.subject,
        ml.message_id,
        ml.created_at,
        ml.scheduled_at,
        ml.delivered_at,
        ml.opened_at,
        ml.open_count,
        ml.bounced_at,
        ml.clicked_at,
        ml.click_count,
        ml.replied_at,
        ml.relationship_prospect_id,

        tl.name as template_name

    from {{ source('outreach', 'mailing') }} as ml
        left join {{ source('outreach', 'prospect') }} as pr
            on ml.relationship_prospect_id = pr.id
        left join last_email_per_prospect as lep
            on pr.id = lep.prospect_id
        left join {{ ref('stg_outreach_templates') }} as tl
            on ml.relationship_template_id = tl.template_id

    where email_id is not null
    qualify row_number() over (partition by email_id order by ml.created_at) = 1
)

select * from final
