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
        e.id as employment_id,
        e.client_team_id,
        e.icp_id,
        e.payroll_legal_entity_id,
        e.employee_id,
        e.eor_contract_id,
        e.gp_contract_id,
        e.gp_contract_id as peo_contract_id, -- the backend structure to generate peo and gp contract is the same
        e.contract_oid,
        e.cost_center_id,
        e.employee_number,

        -- Strings
        e.country as employment_country,
        e.state as employment_state,
        e.status as employment_status,
        e.email,
        e.icp_status,
        case
            when
                e.email like '%@gmail.com' or e.email like '%@yahoo.com' or e.email like '%@hotmail.com'
                or e.email like '%@live.com' or e.email like '%@outlook.com' or e.email like '%@icloud.com'
                or e.email like '%@me.com' or e.email like '%@mac.com'
                then 'personal'
            else 'work'
        end as email_type,

        -- Numerics
        e.pto_yearly_allowance,

        -- Booleans
        e.registered_by_icp as is_registered_by_icp,
        e.work_visa as has_work_visa,
        e.migrated_from_previous_payroll_provider as is_migrated_from_previous_payroll_provider,
        e.is_start_date_finalized,
        e._fivetran_deleted as is_deleted,

        -- Dates
        e.pto_accrual_start_date,
        e.onboarding_due_date,

        -- Timestamps
        e.created_at,
        e.updated_at,
        e.deel_start_date as deel_payroll_start_date,
        e.registered_by_icp_at,
        e._fivetran_synced

        -- Semi-structured data

    from {{ source('deel_employment', 'employments') }} as e
        left join {{ ref('bad_entities_data') }} as be
            on e.payroll_legal_entity_id = be.entity_id

    where
        e._fivetran_deleted = false
        and {{ filter_out_test_entity_id('e.payroll_legal_entity_id') }}
        and be.entity_id is null
)

select *
from final
