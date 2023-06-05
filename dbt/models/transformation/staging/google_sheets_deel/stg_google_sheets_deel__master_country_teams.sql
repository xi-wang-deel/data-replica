-- stg_google_sheets_deel__master_country_teams.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        _row as row_id,
        country_code_ as country_code,
        country_name_ as country_name,
        region,
        sub_region_ as sub_region,
        entity_name,
        mobility_specialists,
        mobility_regional_lead,
        visa_immigration_assessment,
        prm,
        prm_back_up_ as prm_back_up

    from -- raw.google_sheets.master_country_teams
        {{ source('google_sheets', 'master_country_teams') }}
)

select *
from final
