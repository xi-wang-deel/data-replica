-- int_ba_contract_benefits_history_unified

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

-- TO-DO: Consider renaming this to changelog

-- Table logic: Unify snapshots from before the bi-temporal re-factor on Jan 20, 2025
-- with records from after the re-factor

-- CTE containing unique ID's of snapshots of benefits from before the bi-temporal refactor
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
        cb.dbt_scd_id as unique_key, -- DBT Snapshot ID is the unique key
        cb.id as ba_contract_benefit_id, -- This ID is not unique, as there are multiple DBT Snapshots per ID
        bo.provider_id as client_selected_provider_id,
        bo.plan_id as client_selected_plan_id,
        bo.ended_at as offering_ended_at,
        cb.selected_benefit_provider_id as employee_selected_provider_id,
        cb.selected_benefit_provider_plan_id as employee_selected_plan_id,
        cb.contract_id,
        c.contract_oid,
        cb.offered_through_qle_id,
        cb.offered_through_oe_id,
        cb_stg.benefit_id, -- Take this from staging model as it has been historically backfilled
        cb_stg.event_id, -- Take this from staging model as it has been historically backfilled

        -- Surrogate key to identify unique Benefit enrollments. Use offered_at for EOR, otherwise use offered_through_oe_id for GP
        {{ dbt_utils.generate_surrogate_key([
            'cb.contract_id',
            'cb_stg.benefit_id',
            "case
                when cb_stg.contract_type = 'EOR' then bo.offered_at::string
                else cb_stg.offered_through_oe_id::string
            end"
        ]) }} as enrollment_id,

        -- More specific key to identify unique enrollments to specific employee-selected providers.
        -- This will ultimately be the unique key for benefit enrollments used in downstream models
        {{ dbt_utils.generate_surrogate_key([
            'enrollment_id',
            'employee_selected_provider_id',
            'employee_selected_plan_id'
        ]) }} as enrollment_to_employee_selection_id,

        -- Strings
        'snapshot' as source,
        cb.contract_type,
        cb.rejection_reason,

        -- In the backend, status remains as 'ENROLLED' even when benefit is ended/deleted. This logic fixes that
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
        cb.employee_period_contribution, -- TO-DO: Rename employee and total contributions accordingly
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
        cb.ended_at, -- TO-DO: Rename to opted_out_at or something to that effect
        cb.created_at,
        cb.updated_at,
        cb.enrolled_at, -- TO-DO: Maybe consolidated with estimated_enrolled_at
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
        left join {{ ref('stg_deel_benefits__contract_benefit_offerings') }} as bo
            on cb.id = bo.ba_contract_benefit_id
        inner join {{ ref('stg_deel_benefits__contract_benefits') }} as cb_stg
            on cb.id = cb_stg.ba_contract_benefit_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on cb.contract_id = c.contract_id
    where cb._fivetran_deleted = false

    union all

    -- All records from after bi-temporal refactor (i.e. effective_from and effective_to were implemented on jan 20 2025)
    select

        -- ID's
        cb.ba_contract_benefit_id as unique_key, -- Contract Benefit ID is now unique, as each ID represents a "snapshot" of a benefit enrollment
        cb.ba_contract_benefit_id,
        bo.provider_id as client_selected_provider_id,
        bo.plan_id as client_selected_plan_id,
        bo.ended_at as offering_ended_at,
        cb.selected_benefit_provider_id as employee_selected_provider_id,
        cb.selected_benefit_provider_plan_id as employee_selected_plan_id,
        cb.contract_id,
        c.contract_oid,
        cb.offered_through_qle_id,
        cb.offered_through_oe_id,
        cb.benefit_id,
        cb.event_id,

        -- Surrogate key to identify unique Benefit enrollments. Use offered_at for EOR, otherwise use offered_through_oe_id for GP
        {{ dbt_utils.generate_surrogate_key([
            'cb.contract_id',
            'cb.benefit_id',
            "case
                when cb.contract_type = 'EOR' then bo.offered_at::string
                else cb.offered_through_oe_id::string
            end"
        ]) }} as enrollment_id,

        -- More specific key to identify unique enrollments to specific employee-selected providers.
        -- This will ultimately be the unique key for benefit enrollments used in downstream models
        {{ dbt_utils.generate_surrogate_key([
            'enrollment_id',
            'employee_selected_provider_id',
            'employee_selected_plan_id'
        ]) }} as enrollment_to_employee_selection_id,

        -- Strings
        'bitemporal_model' as source,
        cb.contract_type,
        cb.rejection_reason,
        cb.status, -- After the bi-temporal re-factor, statuses are now accurate and the deleted_at field is no longer used
        cb.employee_gender,
        cb.employee_contribution_type,
        cb.contribution_period,
        cb.client_contribution_type,

        -- Numerics
        cb.client_contribution_value,
        cb.client_min_contribution,
        cb.client_max_contribution,
        cb.employee_period_contribution, -- TO-DO: Rename employee vs. toal contributions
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
        {{ ref('stg_deel_benefits__contract_benefits') }} as cb
        left join benefits_before_bitemporal_refactor as old_benefits
            on cb.ba_contract_benefit_id = old_benefits.id
        left join {{ ref('stg_deel_benefits__contract_benefit_offerings') }} as bo
            on cb.ba_contract_benefit_id = bo.ba_contract_benefit_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on cb.contract_id = c.contract_id
    where
        cb.created_at >= '2025-01-20'
        and not (cb.effective_from is null and cb.effective_to is null)
        and old_benefits.id is null

),

-- Use the following CTE to filter out all snapshot records taken after the bitemporal model records started per Enrollment
-- Also use this to get the first timestamp in which the benefit was recorded as enrolled
min_bitemporal as (

    select
        u.enrollment_to_employee_selection_id,
        min(case when u.status = 'ENROLLED' then u.effective_from end) as estimated_enrolled_at,
        min(case when u.source = 'bitemporal_model' then u.effective_from end) as min_effective_from_in_bitemporal_model
    from main_union as u
    group by 1

),

final as (

    select

        -- ID's
        main_union.unique_key,
        main_union.ba_contract_benefit_id,
        main_union.client_selected_provider_id,
        main_union.client_selected_plan_id,
        main_union.offering_ended_at,
        main_union.employee_selected_provider_id,
        main_union.employee_selected_plan_id,
        main_union.contract_id,
        main_union.contract_oid,
        main_union.offered_through_qle_id,
        main_union.offered_through_oe_id,
        main_union.benefit_id,
        main_union.event_id,
        main_union.enrollment_id,
        main_union.enrollment_to_employee_selection_id,

        -- Strings
        main_union.source,
        main_union.contract_type,
        main_union.rejection_reason,
        main_union.status,
        main_union.employee_gender,
        main_union.employee_contribution_type,
        main_union.contribution_period,
        main_union.client_contribution_type,

        -- Numerics
        main_union.client_contribution_value,
        main_union.client_min_contribution,
        main_union.client_max_contribution,
        main_union.employee_period_contribution,
        main_union.client_period_contribution,
        main_union.employee_coverage_cost,
        main_union.dependents_coverage_cost,
        main_union.employee_total_contribution,
        main_union.employee_contribution_value,
        main_union.employee_max_contribution,
        main_union.employee_min_contribution,
        main_union.client_total_contribution,
        main_union.employee_age,
        main_union.total_period_contribution,

        -- Booleans
        main_union.is_employee_tobacco_user,
        main_union.has_employee_disability,
        main_union.cover_all,
        main_union.cover_dependents,

        -- Dates
        -- Timestamps
        min_bitemporal.estimated_enrolled_at,
        main_union.ended_at,
        main_union.created_at,
        main_union.updated_at,
        case
            when lower(main_union.contract_type) = 'gp' and main_union.created_at >= '2024-11-01' then main_union.enrolled_at
            else min_bitemporal.estimated_enrolled_at
        end as enrolled_at,
        main_union.deleted_at,
        main_union.benefit_enrollment_window_starts_at,
        main_union.benefit_enrollment_window_ends_at,
        main_union.first_billing_at,
        main_union.coverage_start_at,
        main_union.billing_ended_at,
        main_union.offered_at,
        main_union.effective_from,
        main_union.effective_to

    from main_union
        left join min_bitemporal
            on main_union.enrollment_to_employee_selection_id = min_bitemporal.enrollment_to_employee_selection_id
    where -- For each benefit, make sure there are no records from the snapshot model from after the bitemporal model records started
        main_union.effective_from <= coalesce(min_bitemporal.min_effective_from_in_bitemporal_model, '2100-01-01')
        or main_union.source = 'bitemporal_model'

)

select *
from final
