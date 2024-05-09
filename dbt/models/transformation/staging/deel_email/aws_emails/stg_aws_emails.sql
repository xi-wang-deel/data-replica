-- stg_aws_emails.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

with union_emails as (
    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails') }}
    where created_at < '2024-04-01'

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2024_04') }}
    where _fivetran_deleted = false

    union all

    select
        id as email_id,
        created_at as email_created_at,
        to_address as email_address,
        template_id as email_template_name,
        subject as email_subject,
        data as email_data,
        other_recipients,
        updated_at as email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('mail_db_public', 'sent_mails_p2024_05') }}
    where _fivetran_deleted = false
),

final as (
    select
        email_id,
        email_created_at,
        email_address,
        email_template_name,
        email_subject,
        email_data,
        other_recipients,
        email_updated_at,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from union_emails
    qualify row_number() over (partition by email_id order by email_created_at) = 1
)

select *
from final
