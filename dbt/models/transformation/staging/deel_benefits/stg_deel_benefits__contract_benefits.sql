-- stg_deel_benefits__contract_benefits.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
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
        event_id,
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
        try_to_number(client_contribution_value::varchar) as client_contribution_value,
        try_to_number(client_min_contribution::varchar) as client_min_contribution,
        try_to_number(client_max_contribution::varchar) as client_max_contribution,
        try_to_number(employee_period_contribution::varchar) as employee_period_contribution,
        try_to_number(client_period_contribution::varchar) as client_period_contribution,
        try_to_number(employee_coverage_cost::varchar) as employee_coverage_cost,
        try_to_number(dependents_coverage_cost::varchar) as dependents_coverage_cost,
        try_to_number(employee_total_contribution::varchar) as employee_total_contribution,
        try_to_number(employee_contribution_value::varchar) as employee_contribution_value,
        try_to_number(employee_max_contribution::varchar) as employee_max_contribution,
        try_to_number(employee_min_contribution::varchar) as employee_min_contribution,
        try_to_number(client_total_contribution::varchar) as client_total_contribution,
        employee_age,
        number_of_dependents,
        -- Booleans
        employee_is_tobacco_user as is_employee_tobacco_user,
        employee_has_disability as has_employee_disability,
        cover_dependents,
        cover_all,
        -- Dates
        -- Timestamps
        ended_at::timestamp_tz as ended_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        enrolled_at::timestamp_tz as enrolled_at,
        deleted_at::timestamp_tz as deleted_at,
        benefit_enrollment_window_starts_at::timestamp_tz as benefit_enrollment_window_starts_at,
        benefit_enrollment_window_ends_at::timestamp_tz as benefit_enrollment_window_ends_at,
        first_billing_date::timestamp_tz as first_billing_at,
        coverage_start_date::timestamp_tz as coverage_start_at,
        billing_ended_at::timestamp_tz as billing_ended_at,
        effective_from::timestamp_tz as effective_from,
        effective_to::timestamp_tz as effective_to
    -- Semi-structured data
    from {{ source('deel_benefits_stream', 'contract_benefits') }}
    where
        "_meta/op" != 'd'
        and effective_from <= current_timestamp
        and asserted_from <= current_timestamp
        and (asserted_to > current_timestamp or asserted_to is null)
)

select *
from final
