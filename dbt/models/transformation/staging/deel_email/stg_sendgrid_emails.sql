-- stg_sendgrid_emails.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

with final as (
    select
        ev.sg_message_id as email_id,
        ev.email as email_address,
        cp.campaign_title,
        cp.subject as email_subject,
        cp.plain_content as email_data,
        max(iff(ev.pool_name = 'Transactional', true, false)) as is_transactional, -- max just in case there will be few events with diff pool_name per sg_message_id
        min(ev.timestamp) as email_created_at

    from
        {{ source('sendgrid', 'event') }} as ev
        left join {{ ref('stg_sendgrid_campaigns') }} as cp
            on ev.campaign_id = cp.campaign_id
    where ev.sg_message_id is not null
    group by 1, 2, 3, 4, 5
    qualify row_number() over (partition by email_id order by email_created_at) = 1
)

select * from final
