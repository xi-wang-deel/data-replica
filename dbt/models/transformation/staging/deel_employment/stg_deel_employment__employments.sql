{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as employment_id,
    client_team_id,
    icp_id,
    payroll_legal_entity_id,
    employee_id,
    eor_contract_id,
    gp_contract_id,
    contract_oid,
    cost_center_id,
    employee_number,

    -- Strings
    country as employment_country,
    state as employement_state,
    status as employment_status,
    email,
    icp_status,

    -- Numerics
    pto_yearly_allowance,

    -- Booleans
    registered_by_icp as is_registered_by_icp,
    work_visa as has_work_visa,
    migrated_from_previous_payroll_provider as is_migrated_from_previous_payroll_provider,
    _fivetran_deleted as is_deleted,

    -- Dates
    pto_accrual_start_date,

    -- Timestamps
    created_at,
    updated_at,
    registered_by_icp_at,
    dbt_updated_at,
    dbt_valid_to,
    dbt_valid_from,
    _fivetran_synced

    -- Semi-structured data

from {{ active_snapshot('deel_employment__employments_snapshot') }}
