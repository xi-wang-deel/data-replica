-- stg_deel_public__service_reports

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as servicereports_id,
        profileid as profile_id,
        periodid as period_id,
        equipmentid as equipment_id,
        contractid as contract_id,
        organizationid as organization_id,
        invoiceid as invoice_id,
        teamid as team_id,
        dpaagreementid as dpa_agreement_id,
        guaranteeid as guarantee_id,
        hofy_equipment_id,
        wework_access_id,
        hris_monthly_snapshot_id,
        public_id,
        travel_insurance_id,
        health_insurance_id,

        -- Strings
        description,
        type,
        status,

        -- Numerics
        amount,
        count,

        -- Timestamps
        createdat as created_at,
        deletedat as deleted_at

        -- Semi-structured data

    from {{ source('deel_public', 'servicereports') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
        and id != '30595700'
)

select *
from final
