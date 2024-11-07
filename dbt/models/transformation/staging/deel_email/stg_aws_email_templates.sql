-- stg_aws_email_templates.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

select
    id as template_id,
    timestamp as template_created_at,
    name as template_name,
    subject,
    sendgrid as sendgrid_template_id,
    test as template_data,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'template') }}
where _fivetran_deleted = false
