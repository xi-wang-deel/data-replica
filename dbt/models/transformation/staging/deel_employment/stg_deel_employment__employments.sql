-- stg_deel_employment__employments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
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
        state as employment_state,
        status as employment_status,
        email,
        icp_status,
        case
            when
                email like '%@gmail.com' or email like '%@yahoo.com' or email like '%@hotmail.com'
                or email like '%@live.com' or email like '%@outlook.com' or email like '%@icloud.com'
                or email like '%@me.com' or email like '%@mac.com'
                then 'personal'
            else 'work'
        end as email_type,

        -- Numerics
        pto_yearly_allowance,

        -- Booleans
        registered_by_icp as is_registered_by_icp,
        work_visa as has_work_visa,
        migrated_from_previous_payroll_provider as is_migrated_from_previous_payroll_provider,
        is_start_date_finalized,
        _fivetran_deleted as is_deleted,

        -- Dates
        pto_accrual_start_date,
        onboarding_due_date,

        -- Timestamps
        created_at,
        updated_at,
        registered_by_icp_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_employment', 'employments') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
        and and payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')
)

select *
from final
