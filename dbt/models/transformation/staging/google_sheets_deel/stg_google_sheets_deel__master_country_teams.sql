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
        -- entity_name,
        mobility_specialists,
        mobility_regional_lead,
        visaimmigration_assessment as visa_immigration_assessment,
        prm,
        prm_back_up,
        hrx_country_owners,
        fintech_owners,
        cfm,
        hrx_regional_team_lead as hrx_regional_team_lead_,
        fintech_backup as fintech_backup_,
        legal_commercial as legal_commercial_,
        treasury_owners as treasury_owners_,
        payroll_team_lead as payroll_team_lead_,
        treasury_backup as treasury_backup_,
        legal_employment_contractors as legal_employment_contractors_,
        support_country_specialist_back_up as support_country_specialist_back_up_,
        mobility_invoicing as mobility_invoicing_,
        mobility_specialists_backup as mobility_specialists_backup_,
        visaimmigration_assessment_back_up as visa_immigration_assessment_back_up_,
        payroll_regional_lead,
        inserted_at::timestamp_tz as data_ingested_at

    from -- raw.google_sheets.master_country_teams
        {{ source('google_sheets_inhouse_ingestion', 'master_country_teams') }}
)

select *
from final
