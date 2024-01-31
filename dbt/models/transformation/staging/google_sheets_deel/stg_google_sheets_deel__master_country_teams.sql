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
        prm_back_up_ as prm_back_up,
        hrx_country_owners,
        fintech_owners,
        cfm,
        hrx_regional_team_lead_,
        fintech_backup_,
        legal_commercial_,
        treasury_owners_,
        payroll_team_lead_,
        treasury_backup_,
        legal_employment_contractors_,
        support_country_specialist_back_up_,
        mobility_invoicing_,
        mobility_specialists_backup_,
        visa_immigration_assessment_back_up_,
        payroll_regional_lead,
        _fivetran_synced as data_ingested_at

    from -- raw.google_sheets.master_country_teams
        {{ source('google_sheets', 'master_country_teams') }}
)

select *
from final
