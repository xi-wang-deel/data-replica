-- int_aws_emails.sql

{{ config(
    materialized = 'incremental',
    schema = 'emails',
    unique_key = 'email_id',
    tags = ['daily', 'emails'],
    full_refresh = False
) }}

with final as (
    select * from {{ ref('stg_aws_recent_emails') }}
)

select * from final
