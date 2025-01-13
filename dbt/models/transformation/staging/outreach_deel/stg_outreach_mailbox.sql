--stg_outreach_mailbox.sql

{{ config(
    materialized = 'view',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

with outreach_mailbox as (
    select
        mb.id as mailbox_id,
        mb.user_id as mailbox_user_id,
        mb.created_at as mailbox_created_at,
        mb.email as mailbox_email,
        mb.email_provider as mailbox_email_provider
    from {{ source('outreach', 'mailbox') }} as mb

)

select * from outreach_mailbox
