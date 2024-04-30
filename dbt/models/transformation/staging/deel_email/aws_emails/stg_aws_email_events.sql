-- stg_aws_email_events.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

with final as (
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
    from {{ source('mail_db_public', 'events') }}
    where created_at < '2024-04-01'

    union all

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
    from {{ source('mail_db_public', 'events_p2024_04') }}


    union all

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
    from {{ source('mail_db_public', 'events_p2024_05') }}
)

select *
from final
