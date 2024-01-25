-- int_aws_email_events.sql

{{ config(
    materialized = 'incremental',
    schema = 'emails',
    unique_key = 'event_id',
    tags = ['daily', 'emails'],
    full_refresh = False
) }}

with final as (
    select * from {{ ref('stg_aws_recent_email_events') }}
)

select * from final
