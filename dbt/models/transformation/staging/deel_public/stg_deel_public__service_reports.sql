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
        --expected format is YYYY-MM, but we had a pipeline issue receiving in YYYY-MM-DD. THis solves that while dev fixes the problem
        coalesce(to_char(try_to_date(periodid, 'YYYY-MM-DD'), 'YYYY-MM'), periodid) as period_id,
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
)

select *
from final
