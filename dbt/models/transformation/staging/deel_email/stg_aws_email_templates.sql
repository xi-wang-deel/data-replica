-- stg_aws_email_templates.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_emails',
) }}

-- this data doesn't get updates since 2023-10-30, keeping for downstream use
select
    id as template_id,
    sendgrid as sendgrid_template_id,
    name as template_name,
    subject,
    test as template_data,
    timestamp as template_created_at,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('mail_db_public', 'template') }}
where _fivetran_deleted = false
