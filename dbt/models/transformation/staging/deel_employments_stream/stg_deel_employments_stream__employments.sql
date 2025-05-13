-- stg_deel_employments_stream__employments

{{
  config(
    materialized = 'view',
    schema = 'deel_employments_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as employment_id,

        -- IDs
        payroll_legal_entity_id,
        icp_id,
        client_team_id,
        organization_id,
        eor_contract_id,
        migrated_from_previous_payroll_provider,
        employee_id,
        external_payroll_employee_id,
        provider_id,
        cost_center_id,
        gp_contract_id,
        contract_oid,

        -- Strings
        state,
        employee_number,
        payroll_note,
        country,
        "_meta/op" as meta_op,
        icp_status,
        email,
        status,

        -- Numerics
        offboarded_by,
        registered_by,
        pto_yearly_allowance,

        -- Booleans
        work_visa,
        registered_by_icp,
        offboarded_by_icp,
        is_start_date_finalized,

        -- Dates
        onboarding_due_date,
        offboarded_by_icp_at,
        registered_by_icp_at,
        pto_accrual_start_date,
        deel_start_date,

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        flow_published_at,
        created_at

    from {{ source('deel_employment_stream', 'employments_live') }}
    where "_meta/op" != 'd'
)

select *
from final
