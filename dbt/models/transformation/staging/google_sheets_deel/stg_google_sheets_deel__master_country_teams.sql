-- stg_google_sheets_deel__master_country_teams.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        _row as row_id,
        country_code,
        country_name,
        region,
        sub_region,
        mobility_specialists,
        mobility_regional_lead,
        visa_immigration_assessment

    from -- raw.google_sheets.master_country_teams
        {{ source('google_sheets', 'master_country_teams') }}
)

select *
from final
