--stg_aws_emails.sql
{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

with final as (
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
    where _fivetran_deleted = false
)

select * from final
