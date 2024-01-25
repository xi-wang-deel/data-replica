{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

{% set current_month_table = get_aws_table_name('raw.mail_db_public.sent_mails_p') %}
{% set last_month_table = get_aws_table_name('raw.mail_db_public.sent_mails_p', is_last_month=True) %}

with last_month as (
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
    from {{ last_month_table }}
    where _fivetran_deleted = false
),

current_month as (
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
    from {{ current_month_table }}
    where _fivetran_deleted = false
),

final as (
    select * from last_month
    union
    select * from current_month
)

select * from final
