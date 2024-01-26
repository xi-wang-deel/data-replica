{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

{% set current_month_table = get_aws_table_name('raw.mail_db_public.events_p') %}
{% set last_month_table = get_aws_table_name('raw.mail_db_public.events_p', is_last_month=True) %}

with last_month as (
    select
        id as event_id,
        created_at as event_created_at,
        type as event_type,
        event_count,
        data as event_data,
        mail_id as email_id,
        mail_timestamp as email_timestamp,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ last_month_table }}
),

current_month as (
    select
        id as event_id,
        created_at as event_created_at,
        type as event_type,
        event_count,
        data as event_data,
        mail_id as email_id,
        mail_timestamp as email_timestamp,
        _fivetran_id,
        _fivetran_deleted,
        _fivetran_synced
    from {{ current_month_table }}
),

final as (
    select * from last_month
    union
    select * from current_month
)

select * from final
