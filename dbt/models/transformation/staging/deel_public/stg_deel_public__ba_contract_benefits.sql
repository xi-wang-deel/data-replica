-- stg_deel_public__ba_contract_benefits.sql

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
        id as ba_contract_benefit_id,
        selected_benefit_provider_id,
        selected_benefit_provider_plan_id,
        benefit_id,
        contract_id,
        offered_through_qle_id,
        offered_through_oe_id,
        -- Strings
        contract_type,
        rejection_reason,
        case
            when
                status not in ('OPTED_OUT_PENDING_PROCESS', 'OPTED_OUT', 'EXPIRED')
                and (
                    ended_at < current_timestamp()
                    or deleted_at is not null
                ) then 'NOT_ENROLLED'
            else status
        end as status,
        employee_gender,
        employee_contribution_type,
        contribution_period,
        client_contribution_type,
        -- Numerics
        client_contribution_value,
        client_min_contribution,
        client_max_contribution,
        employee_period_contribution,
        client_period_contribution,
        employee_coverage_cost,
        dependents_coverage_cost,
        employee_total_contribution,
        employee_contribution_value,
        employee_max_contribution,
        employee_min_contribution,
        client_total_contribution,
        employee_age,
        number_of_dependents,
        -- Booleans
        employee_is_tobacco_user as is_employee_tobacco_user,
        employee_has_disability as has_employee_disability,
        cover_dependents,
        cover_all,
        -- Dates
        -- Timestamps
        ended_at,
        created_at,
        updated_at,
        enrolled_at,
        deleted_at,
        benefit_enrollment_window_starts_at,
        benefit_enrollment_window_ends_at,
        first_billing_date as first_billing_at,
        coverage_start_date as coverage_start_at,
        billing_ended_at,
        effective_from,
        effective_to
    -- Semi-structured data
    from {{ source('deel_benefits', 'contract_benefits') }}
    where
        _fivetran_deleted = false
        and effective_from <= current_timestamp
        and (effective_to > current_timestamp or effective_to is null)
        and asserted_from <= current_timestamp
        and (asserted_to > current_timestamp or asserted_to is null)
)

select *
from final
