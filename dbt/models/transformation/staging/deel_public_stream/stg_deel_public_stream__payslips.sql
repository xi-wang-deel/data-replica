-- stg_deel_public_stream__payslips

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
        id as payslip_id,

        -- IDs
        hris_contract_id,
        eorcontractid,
        escalated_by_id,
        peo_contract_id,
        employeeid,
        contract_id,
        payroll_package_id,
        organization_id,
        payroll_event_external_id,
        global_payroll_contract_id,
        ai_invalidation_reason,
        uploaderid,
        rejectedbyid,

        -- Strings
        status,
        rejectreason,
        payroll_event_external_reference,
        "_meta/op" as meta_op,
        file,
        rejection_type,
        payroll_event_external_type,

        -- Numerics
        published_by,

        -- Booleans
        is_escalated,

        -- Dates
        "to",
        "from",

        -- Timestamps

        -- Semi-structured data

        ai_approval_logs,

        -- Other
        updatedat,
        createdat,
        uploadedat,
        escalated_at,
        deletedat,
        rejectedat,
        schedule_publishing_date,
        flow_published_at,
        published_at

    from {{ source('deel_public_stream', 'payslips') }}
    where meta_op != 'd'
)

select *
from final
