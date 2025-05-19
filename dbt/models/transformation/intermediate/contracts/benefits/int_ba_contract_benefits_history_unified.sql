-- int_ba_contract_benefits_history_unified.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with benefits_before_bitemporal_refactor as (

    select distinct id
    from {{ ref('deel_public__ba_contract_benefits_snapshot') }}
    where
        effective_from is null
        and effective_to is null

),

main_union as (

    select
        -- ID's
        cb.dbt_scd_id as unique_key,
        cb.id as ba_contract_benefit_id,
        bo.provider_id as client_selected_provider_id,
        bo.plan_id as client_selected_plan_id,
        bo.ended_at as offering_ended_at,
        cb.selected_benefit_provider_id as employee_selected_provider_id,
        cb.selected_benefit_provider_plan_id as employee_selected_plan_id,
        cb.contract_id,
        cb.offered_through_qle_id,
        cb.offered_through_oe_id,
        cb.benefit_id,
        cb_stg.event_id, -- Take this from staging model as it has been historically backfilled
        {{ dbt_utils.generate_surrogate_key([
            'cb.contract_id',
            'cb_stg.benefit_id',
            "case
                when cb_stg.contract_type = 'EOR' then bo.offered_at::string
                else cb_stg.offered_through_oe_id::string
            end"
        ]) }} as enrollment_id,
        {{ dbt_utils.generate_surrogate_key([
            'enrollment_id',
            'employee_selected_provider_id',
            'employee_selected_plan_id'
        ]) }} as enrollment_to_employee_selection_id,

        -- Strings
        'snapshot' as source,
        cb.contract_type,
        cb.rejection_reason,
        case
            when
                cb.status not in ('OPTED_OUT_PENDING_PROCESS', 'OPTED_OUT', 'EXPIRED')
                and (
                    cb.ended_at < current_timestamp()
                    or cb.deleted_at is not null
                ) then 'NOT_ENROLLED'
            else cb.status
        end as status,
        cb.employee_gender,
        cb.employee_contribution_type,
        cb.contribution_period,
        cb.client_contribution_type,

        -- Numerics
        cb.client_contribution_value,
        cb.client_min_contribution,
        cb.client_max_contribution,
        cb.employee_period_contribution,
        cb.client_period_contribution,
        cb.employee_coverage_cost,
        cb.dependents_coverage_cost,
        cb.employee_total_contribution,
        cb.employee_contribution_value,
        cb.employee_max_contribution,
        cb.employee_min_contribution,
        cb.client_total_contribution,
        cb.employee_age,
        cb.employee_period_contribution + cb.client_period_contribution as total_period_contribution,
        -- Booleans
        cb.employee_is_tobacco_user as is_employee_tobacco_user,
        cb.employee_has_disability as has_employee_disability,
        cb.cover_all,
        cb.cover_dependents,
        -- Dates
        -- Timestamps
        cb.ended_at,
        cb.created_at,
        cb.updated_at,
        cb.enrolled_at,
        cb.deleted_at,
        cb.benefit_enrollment_window_starts_at,
        cb.benefit_enrollment_window_ends_at,
        cb.first_billing_date as first_billing_at,
        cb.coverage_start_date as coverage_start_at,
        cb.billing_ended_at,
        bo.offered_at,

        to_timestamp_ntz(cb.dbt_valid_from) as effective_from,
        to_timestamp_ntz(coalesce(cb.dbt_valid_to, cb_stg.effective_to)) as effective_to
    from {{ ref('deel_public__ba_contract_benefits_snapshot') }} as cb
        inner join benefits_before_bitemporal_refactor as old_benefits
            on cb.id = old_benefits.id
        left join {{ ref('stg_deel_public__ba_contract_benefit_offerings') }} as bo
            on cb.id = bo.ba_contract_benefit_id
        inner join {{ ref('stg_deel_public__ba_contract_benefits') }} as cb_stg on cb.id = cb_stg.ba_contract_benefit_id
    where cb._fivetran_deleted = false

    union all

    -- all records from after effective_from and effective_to were implemented on jan 20 2025
    select

        -- ID's
        cb.ba_contract_benefit_id as unique_key,
        cb.ba_contract_benefit_id,
        bo.provider_id as client_selected_provider_id,
        bo.plan_id as client_selected_plan_id,
        bo.ended_at as offering_ended_at,
        cb.selected_benefit_provider_id as employee_selected_provider_id,
        cb.selected_benefit_provider_plan_id as employee_selected_plan_id,
        cb.contract_id,
        cb.offered_through_qle_id,
        cb.offered_through_oe_id,
        cb.benefit_id,
        cb.event_id,
        {{ dbt_utils.generate_surrogate_key([
            'cb.contract_id',
            'cb.benefit_id',
            "case
                when cb.contract_type = 'EOR' then bo.offered_at::string
                else cb.offered_through_oe_id::string
            end"
        ]) }} as enrollment_id,
        {{ dbt_utils.generate_surrogate_key([
            'enrollment_id',
            'employee_selected_provider_id',
            'employee_selected_plan_id'
        ]) }} as enrollment_to_employee_selection_id,

        -- Strings
        'bitemporal_model' as source,
        cb.contract_type,
        cb.rejection_reason,
        cb.status,
        cb.employee_gender,
        cb.employee_contribution_type,
        cb.contribution_period,
        cb.client_contribution_type,

        -- Numerics
        cb.client_contribution_value,
        cb.client_min_contribution,
        cb.client_max_contribution,
        cb.employee_period_contribution,
        cb.client_period_contribution,
        cb.employee_coverage_cost,
        cb.dependents_coverage_cost,
        cb.employee_total_contribution,
        cb.employee_contribution_value,
        cb.employee_max_contribution,
        cb.employee_min_contribution,
        cb.client_total_contribution,
        cb.employee_age,
        cb.employee_period_contribution + cb.client_period_contribution as total_period_contribution,
        -- Booleans
        cb.is_employee_tobacco_user,
        cb.has_employee_disability,
        cb.cover_all,
        cb.cover_dependents,
        -- Dates
        -- Timestamps
        cb.ended_at,
        cb.created_at,
        cb.updated_at,
        cb.enrolled_at,
        cb.deleted_at,
        cb.benefit_enrollment_window_starts_at,
        cb.benefit_enrollment_window_ends_at,
        cb.first_billing_at,
        cb.coverage_start_at,
        cb.billing_ended_at,
        bo.offered_at,

        to_timestamp_ntz(cb.effective_from) as effective_from,
        to_timestamp_ntz(cb.effective_to) as effective_to

    from
        {{ ref('stg_deel_public__ba_contract_benefits') }} as cb
        left join benefits_before_bitemporal_refactor as old_benefits
            on cb.ba_contract_benefit_id = old_benefits.id
        left join {{ ref('stg_deel_public__ba_contract_benefit_offerings') }} as bo
            on cb.ba_contract_benefit_id = bo.ba_contract_benefit_id
    where
        cb.created_at >= '2025-01-20'
        and not (cb.effective_from is null and cb.effective_to is null)
        and old_benefits.id is null

),

-- Use the following CTE's to filter out all snapshot records taken after the bitemporal model records started per Enrollment
min_bitemporal as (

    select
        enrollment_id,
        min(effective_from) as min_effective_from
    from main_union
    where source = 'bitemporal_model'
    group by 1

),

final as (

    select main_union.*
    from main_union
        left join min_bitemporal
            on main_union.enrollment_id = min_bitemporal.enrollment_id
    where
        main_union.effective_from <= coalesce(min_bitemporal.min_effective_from, '2100-01-01')
        or main_union.source = 'bitemporal_model'

)

select *
from final
