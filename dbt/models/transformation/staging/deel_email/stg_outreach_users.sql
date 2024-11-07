--stg_outreach_users.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

with outreach_users as (
    select
        u.id as outreach_user_id,
        u.name as outreach_user_name,
        u.email as outreach_user_email,
        u.custom_1 as outreach_region,
        u.custom_2 as outreach_sub_region
    from {{ source('outreach', 'users') }} as u
)

select * from outreach_users
