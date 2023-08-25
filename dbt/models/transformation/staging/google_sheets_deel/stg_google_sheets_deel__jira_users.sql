-- stg_google_sheets_deel__jira_users.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        user_id,
        user_name,
        user_status,
        last_seen_in_jira_software_letsdeel,
        email,
        _fivetran_synced

    from -- raw.google_sheets.jira_users
        {{ source('google_sheets', 'jira_users') }}
)

select *
from final
