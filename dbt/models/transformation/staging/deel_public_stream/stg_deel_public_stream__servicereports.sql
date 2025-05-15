-- stg_deel_public_stream__servicereports

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as service_report_id,

        -- IDs
        invoiceid as invoice_id,
        organizationid as organization_id,
        public_id,
        contractid as contract_id,
        hris_monthly_snapshot_id,
        equipmentid,
        health_insurance_id,
        periodid,
        wework_access_id,
        travel_insurance_id,
        guaranteeid,
        hofy_equipment_id,
        profileid,
        teamid,
        dpaagreementid,

        -- Strings
        "_meta/op" as meta_op,
        description,
        reason,
        type,
        status,

        -- Numerics
        tax_rate,
        amount,
        count,

        -- Booleans
        is_credit,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        metadata,


        -- Other
        deletedat,
        createdat,
        flow_published_at

    from {{ source('deel_public_stream', 'servicereports_live') }}
    where meta_op != 'd'
)

select *
from final
