--stg_outreach_mailbox.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

with outreach_mailbox as (
    select
        mb.id as mailbox_id,
        mb.user_id as mailbox_user_id
    from {{ source('outreach', 'mailbox') }} as mb

)

select * from outreach_mailbox
