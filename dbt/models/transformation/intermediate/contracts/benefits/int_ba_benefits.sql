-- int_ba_benefits

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with

-- Get the most recent row per benefit. Use the enrollment_to_employee_selection_id as the unique identifier per benefit.
-- Note: In old snapshots, a single ba_contract_benefit_id could change providers and therefore have different enrollment_to_employee_selection_id's.
-- To avoid confusion from these old benefits, also only get the latest record per ba_contract_benefit_id.
ba_contract_benefits_pre_filter as (

    select
        *,
        case
            when source = 'bitemporal_model' then 1
            else 2
        end as source_custom_order, -- Make a custom ordering column that treats rows from the bitemporal model as first priority
        row_number() over ( -- Then, make sure to label rows from the bitemporal model as row 1 if they exist
            partition by enrollment_id
            order by source_custom_order asc, effective_from desc, effective_to desc nulls first
        ) as event_rn -- Row number when NOT considering employee-selected provider. This will be used to filter null cases before enrollment. (see next CTE)
    from {{ ref('int_ba_contract_benefits_history_unified') }}
    -- Use this qualify to obtain only the most recent row per enrollment
    qualify row_number() over (
        partition by
            enrollment_to_employee_selection_id
        order by effective_from desc, effective_to desc nulls first
    ) = 1
    and row_number() over (
        partition by
            ba_contract_benefit_id
        order by effective_from desc, effective_to desc nulls first
    ) = 1

),

-- Remove cases where employee_selected_provider was null because it was not yet selected/enrolled.
-- If we don't do this, a single benefit can incorrectly appear as 2 different benefits:
-- One without an employee_selected_provider, and one with.
ba_contract_benefits as (

    select main.*
    from ba_contract_benefits_pre_filter as main
        left join ba_contract_benefits_pre_filter as latest_record
            on
                main.enrollment_id = latest_record.enrollment_id
                and latest_record.event_rn = 1
    where not (
        main.employee_selected_provider_id is null
        and latest_record.employee_selected_provider_id is not null
        and main.status not in ('ENROLLED', 'NOT_ENROLLED')
    )

),

-- Prepare data on Benefit Providers and the benefits they provide
ba_benefit_providers as (

    select
        -- IDs
        p.ba_benefit_provider_id,
        p.benefit_id,
        p.legal_entity_id,
        -- Strings
        p.benefit_type,
        replace(upper(b.name), ' ', '_') as benefit_name,
        p.benefit_provider_name,
        p.country,
        p.currency,
        -- Numerics
        p.billing_period_rule,
        p.eligibility_rule,
        p.eligibility_value,
        -- Booleans
        p.is_administered_by_deel
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from {{ ref('stg_deel_benefits__benefit_providers') }} as p
        left join {{ ref('stg_deel_benefits__benefits') }} as b
            on p.benefit_id = b.benefit_id

),


-- Prepare data on Provider Plans
ba_benefit_provider_plans as (

    select
        -- IDs
        ba_benefit_provider_plan_id,
        -- Strings
        name,
        policy_number,
        description,
        -- Numerics
        -- Booleans
        does_allow_dependents,
        is_hsa_compatible
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from {{ ref('stg_deel_benefits__benefit_provider_plans') }}
),


-- Prepare data on employment type (full-time vs. part-time) and work hours per week. This is used to identify manadatory benefits
time_tracking as (

    select
        contract_oid,
        schedule_employment_type,
        work_hours_per_week
    from {{ ref('int_deel_time_tracking_new') }}
    qualify row_number() over (partition by contract_oid order by schedule_created_at desc) = 1

),

-- Prepare contract-specific data
contracts as (

    select
        contract.contract_id,
        eor_contract.eor_contract_id,
        org.organization_id,
        contract.effective_date as contract_effective_date,
        mile.first_work_date as start_date,
        contract.status,
        contract.country,
        mile.actual_end_date,
        mile.client_signed_at as client_sign_sow_at,
        eor_contract.eor_signed_sow_at as deel_sign_sow_at,
        eor_contract.eor_signed_ea_at as deel_countersign_ea_at,
        mile.worker_signed_at as employee_sign_ea_at,
        mile.end_date as contract_end_date,
        org.legal_company_name_clean,
        coalesce(tt.schedule_employment_type = 'PART_TIME' or sow_contract.employment_type = 'part time', false) as is_part_time,
        coalesce(tt.work_hours_per_week, sow_contract.work_hours_per_week) as work_hours_per_week
    from {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('int_eor_contract_mapping') }} as eor_contract
            on contract.contract_id = eor_contract.contract_id
        left join {{ ref('int_contract_milestone_dates') }} as mile
            on contract.contract_id = mile.contract_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as sow_contract
            on eor_contract.eor_contract_id = sow_contract.eor_contract_id and sow_contract.status = 'active'
        left join {{ ref('stg_deel_eor_experience__termination_flows') }} as termination
            on eor_contract.eor_contract_id = termination.eor_contract_id and termination.status != 'CANCELLED'
        left join {{ ref('int_eor_contract_org_referential') }} as ref
            on eor_contract.eor_contract_id = ref.eor_contract_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on ref.organization_id = org.organization_id
        left join time_tracking as tt
            on contract.contract_oid = tt.contract_oid
),

-- To-do: Decide whether or not to consider this re-factor
-- contracts as (
--
--     select
--         contract.contract_id,
--         contract.eor_contract_id,
--         contract.effective_date as contract_effective_date,
--         contract.start_date,
--         contract.status,
--         contract.actual_end_date,
--         contract.client_signed_at as client_sign_sow_at,
--         contract.eor_signed_sow_at as deel_sign_sow_at,
--         contract.eor_signed_ea_at as deel_countersign_ea_at,
--         contract.worker_signed_at as employee_sign_ea_at,
--         contract.end_date as contract_end_date,
--         contract.company_name as legal_company_name_clean,
--         coalesce(tt.schedule_employment_type = 'PART_TIME' or contract.employment_type = 'part time', false) as is_part_time,
--         coalesce(tt.work_hours_per_week, contract.work_hours_per_week) as work_hours_per_week
--     from (insert int_eor_contracts here) as contract
--         left join time_tracking as tt
--             on contract.contract_oid = tt.contract_oid
-- ),


-- Main logic
main_join as (

    select

        -- ID's
        ba_contract_benefits.enrollment_to_employee_selection_id, -- Used as the unique identifier per benefit
        ba_contract_benefits.ba_contract_benefit_id, -- Keeping the raw ID for easy joining with raw/production tables
        ba_contract_benefits.enrollment_id,
        ba_contract_benefits.contract_id,
        ba_contract_benefits.contract_oid,
        ba_contract_benefits.client_selected_provider_id,
        ba_contract_benefits.client_selected_plan_id,
        ba_contract_benefits.event_id,
        ba_contract_benefits.benefit_id,
        ba_contract_benefits.employee_selected_provider_id,
        ba_contract_benefits.employee_selected_plan_id,
        ba_contract_benefits.offered_through_qle_id,
        ba_contract_benefits.offered_through_oe_id,

        -- Strings

        -- end_at is not a string, but needed for other columns
        -- TO-DO: Rename?
        least_ignore_nulls(ba_contract_benefits.offering_ended_at, ba_contract_benefits.effective_to, contracts.contract_end_date) as end_at,

        iff(contracts.eor_contract_id is not null, 'EOR', ba_contract_benefits.contract_type) as contract_type,
        ba_contract_benefits.rejection_reason,

        -- If the last "snapshot" of a benefit is ENROLLED but only valid until a past date, then it is currently NOT_ENROLLED
        case
            when
                ba_contract_benefits.status = 'ENROLLED' and ba_contract_benefits.effective_to < current_timestamp
                then 'NOT_ENROLLED'
            else ba_contract_benefits.status
        end as status,

        iff(
            contracts.eor_contract_id is not null or ba_contract_benefits.contract_type = 'EOR',
            csp.benefit_name,
            csp.benefit_type
        ) as benefit_type,
        csp.benefit_provider_name as client_selected_provider_name,
        csp.currency as client_selected_provider_currency,
        csp.country as provider_country,
        csp.billing_period_rule as client_selected_provider_billing_period_rule,
        csp.eligibility_rule as client_selected_provider_eligibility_rule,
        csp.eligibility_value as client_selected_provider_eligibility_value,
        csp_plan.name as client_selected_plan_name,
        csp_plan.policy_number as client_selected_plan_policy_number,
        csp_plan.description as client_selected_plan_description,
        ba_contract_benefits.cover_all,
        ba_contract_benefits.cover_dependents,
        iff(
            contracts.eor_contract_id is not null or ba_contract_benefits.contract_type = 'EOR',
            esp.benefit_name,
            esp.benefit_type
        ) as employee_selected_benefit_type,
        esp.benefit_provider_name as employee_selected_provider_name,
        esp.currency as employee_selected_provider_currency,
        esp_plan.name as employee_selected_plan_name,
        esp_plan.policy_number as employee_selected_plan_policy_number,
        esp_plan.description as employee_selected_plan_description,
        ba_contract_benefits.employee_gender,
        ba_contract_benefits.employee_contribution_type,
        ba_contract_benefits.contribution_period,
        ba_contract_benefits.client_contribution_type,
        case
            when end_at is null or end_at > current_date() then 'Active'
            when end_at <= current_date() then 'Terminated'
            else 'Inactive'
        end as provider_custom_status,
        concat(coalesce(contracts.legal_company_name_clean, ''), ' - ', coalesce(split_part(client_selected_plan_name, ' ', 1), ''))
            as benefit_class,
        cbs.participation,
        ebs.participation as employee_participation,

        -- Numerics
        ba_contract_benefits.client_contribution_value,
        ba_contract_benefits.client_min_contribution,
        ba_contract_benefits.client_max_contribution,
        ba_contract_benefits.employee_period_contribution,
        ba_contract_benefits.client_period_contribution,
        ba_contract_benefits.employee_coverage_cost,
        ba_contract_benefits.dependents_coverage_cost,
        ba_contract_benefits.employee_total_contribution,
        ba_contract_benefits.employee_total_contribution + ba_contract_benefits.client_total_contribution as total_annual_contribution,
        ba_contract_benefits.employee_contribution_value,
        ba_contract_benefits.employee_max_contribution,
        ba_contract_benefits.employee_min_contribution,
        ba_contract_benefits.client_total_contribution,
        ba_contract_benefits.total_period_contribution,
        ba_contract_benefits.employee_age,

        -- Booleans
        esp.is_administered_by_deel as is_employee_selected_provider_administered_by_deel,
        csp.is_administered_by_deel as is_client_selected_provider_administered_by_deel,
        csp_plan.is_hsa_compatible,
        ba_contract_benefits.is_employee_tobacco_user,
        ba_contract_benefits.has_employee_disability,
        iff(
            max(ba_contract_benefits.deleted_at) over (
                partition by ba_contract_benefits.contract_id, csp.benefit_type, csp.benefit_name
                order by ba_contract_benefits.created_at asc
            ) is not null, true, false
        ) as has_admin_benefit_change, --TO-DO: Change logic and confirm usage with stakeholders
        iff(
            ba_contract_benefits.deleted_at < to_timestamp_ntz(contracts.start_date), true, false
        ) as is_admin_benefit_change_pre_contract_start_date, --TO-DO: Check this after checking above field
        (
            end_at >= current_date() - interval '3 month'
            or contracts.status in ('in_progress', 'processing_payment')
            or (
                contracts.status in ('completed', 'cancelled', 'user_cancelled')
                and contracts.actual_end_date >= current_date() - interval '3 month'
            )
        )
        and contracts.client_sign_sow_at is not null
        and contracts.deel_sign_sow_at is not null
        and contracts.deel_countersign_ea_at is not null
        and contracts.employee_sign_ea_at is not null
            as is_insurer_list_3_months, -- TO-DO: Check if we already attempted to use is_fully_countersigned before. Also, re-factor to just use is_insurer_list
        (
            end_at >= current_date()
            or contracts.status in ('in_progress', 'processing_payment')
            or (
                contracts.status in ('completed', 'cancelled', 'user_cancelled')
                and contracts.actual_end_date >= current_date()
            )
        )
        and contracts.client_sign_sow_at is not null
        and contracts.deel_sign_sow_at is not null
        and contracts.deel_countersign_ea_at is not null
        and contracts.employee_sign_ea_at is not null
            as is_insurer_list, -- TO-DO: Check if we already attempted to use is_fully_countersigned before
        coalesce(
            ba_contract_benefits.contract_type != 'EOR'
            or csp.is_administered_by_deel = true
            or esp.is_administered_by_deel = true, false
        ) as is_ben_admin,
        -- For is_benefit_mandatory: If both participation fields are null, keep this boolean as null
        case
            when cbs.participation is null and ebs.participation is null then null
            when cbs.participation = 'MANDATORY' then true
            when ebs.participation = 'MANDATORY' then true
            else false
        end as is_benefit_mandatory,
        csp_plan.does_allow_dependents,

        -- Timestamps
        ba_contract_benefits.offered_at,
        ba_contract_benefits.ended_at as opted_out_at, -- TO-DO: Re-factor to remove redundancy
        dateadd(day, -1, date_trunc('month', ba_contract_benefits.ended_at)) as estimated_opted_out_at,
        ba_contract_benefits.ended_at, -- TO-DO: Rename
        ba_contract_benefits.created_at,
        ba_contract_benefits.updated_at,
        ba_contract_benefits.enrolled_at,
        ba_contract_benefits.estimated_enrolled_at,
        ba_contract_benefits.deleted_at,
        greatest_ignore_nulls(ba_contract_benefits.offered_at, contracts.start_date) as start_at,
        --         iff(
        --             ba_contract_benefits.estimated_enrolled_at is not null -- If the benefit has been enrolled
        --             or ( -- Or the contract start date / offering date is in the future and the benefit has not been opted-out / expired
        --                 greatest_ignore_nulls(ba_contract_benefits.offered_at, contracts.start_date)::date > current_date
        --                 and ba_contract_benefits.status not in ('OPTED_OUT_PENDING_PROCESS', 'OPTED_OUT', 'EXPIRED')
        --             ),
        --             greatest_ignore_nulls(ba_contract_benefits.offered_at, contracts.start_date), -- Then return the greatest between offering / contract start date
        --             null
        --         ) as start_at, -- Name can be misleading because it implies enrollment. Name change in-progress in another re-factoring PR
        least_ignore_nulls(
            ba_contract_benefits.offering_ended_at, ba_contract_benefits.effective_to, contracts.contract_end_date, ba_contract_benefits.ended_at
        ) as ended_or_opted_out_at,
        ba_contract_benefits.benefit_enrollment_window_starts_at,
        ba_contract_benefits.benefit_enrollment_window_ends_at,
        ba_contract_benefits.first_billing_at,
        ba_contract_benefits.coverage_start_at,
        ba_contract_benefits.billing_ended_at,
        ba_contract_benefits.effective_from,
        ba_contract_benefits.effective_to,
        to_char(end_at, 'DD-MM-YYYY') as confirmed_end_date_dd_mm_yyyy, -- Double-check this; was incorrectly using start date
        case
            when date_part(day, start_at) = 1 then start_at::date
            else date_trunc(month, dateadd(month, 1, start_at))::date
        end as eligibility_start_date,
        last_day(least_ignore_nulls(ba_contract_benefits.offering_ended_at, contracts.contract_end_date), month)::date as eligibility_end_date,

        coalesce(be.is_skip_discrimination_enabled and db.benefit_id is not null, false) as is_benefit_exception


    from ba_contract_benefits
        left join ba_benefit_providers as csp
            on ba_contract_benefits.client_selected_provider_id = csp.ba_benefit_provider_id
        left join ba_benefit_provider_plans as csp_plan
            on ba_contract_benefits.client_selected_plan_id = csp_plan.ba_benefit_provider_plan_id
        left join ba_benefit_providers as esp
            on ba_contract_benefits.employee_selected_provider_id = esp.ba_benefit_provider_id
        left join ba_benefit_provider_plans as esp_plan
            on ba_contract_benefits.employee_selected_plan_id = esp_plan.ba_benefit_provider_plan_id
        inner join contracts
        --using inner join as getting benefits from contracts that are filtered out in staging contracts model e.g. test ones
            on ba_contract_benefits.contract_id = contracts.contract_id
        left join {{ ref('stg_deel_benefits__benefit_settings') }} as cbs
            on
                csp.benefit_id = cbs.benefit_id
                and csp.legal_entity_id = cbs.legal_entity_id
                and contracts.is_part_time = cbs.is_for_part_time_contracts
                and contracts.work_hours_per_week between cbs.from_work_hours_per_week and cbs.to_work_hours_per_week
                and cbs.participation != 'DISABLED'
        left join {{ ref('stg_deel_benefits__benefit_settings') }} as ebs
            on
                esp.benefit_id = ebs.benefit_id
                and esp.legal_entity_id = ebs.legal_entity_id
                and contracts.is_part_time = ebs.is_for_part_time_contracts
                and contracts.work_hours_per_week between ebs.from_work_hours_per_week and ebs.to_work_hours_per_week
                and ebs.participation != 'DISABLED'
        left join {{ ref('stg_deel_benefits__benefit_exceptions') }} as be
            on
                contracts.organization_id = be.organization_id
                and ba_contract_benefits.benefit_id = be.benefit_id
                and contracts.country = be.country_code
                and contracts.work_hours_per_week between be.from_work_hours_per_week and be.to_work_hours_per_week
                and be.is_skip_discrimination_enabled = true
        left join {{ ref('stg_deel_benefits__discrimination_benefits') }} as db
            on
                ba_contract_benefits.benefit_id = db.benefit_id
                and csp.legal_entity_id = db.legal_entity_id
                and contracts.is_part_time = db.is_for_part_time_contracts
                and contracts.work_hours_per_week between db.from_work_hours_per_week and db.to_work_hours_per_week
),

final as (

    select

        -- ID's
        ba_contract_benefit_id,
        enrollment_id,
        enrollment_to_employee_selection_id,
        contract_id,
        event_id,
        benefit_id,
        client_selected_provider_id,
        client_selected_plan_id,
        employee_selected_provider_id,
        employee_selected_plan_id,
        offered_through_qle_id,
        offered_through_oe_id,

        -- Strings
        contract_type,
        status,
        benefit_type,
        client_selected_provider_name,
        client_selected_provider_currency,
        provider_country,
        client_selected_provider_billing_period_rule,
        client_selected_provider_eligibility_rule,
        client_selected_provider_eligibility_value,
        client_selected_plan_name,
        client_selected_plan_policy_number,
        client_selected_plan_description,
        employee_selected_benefit_type,
        employee_selected_provider_name,
        employee_selected_provider_currency,
        employee_selected_plan_name,
        employee_selected_plan_policy_number,
        employee_selected_plan_description,
        employee_gender,
        employee_contribution_type,
        contribution_period,
        client_contribution_type,
        provider_custom_status,
        benefit_class,
        participation,
        employee_participation,
        rejection_reason,

        -- Numerics
        client_contribution_value,
        client_min_contribution,
        client_max_contribution,
        employee_period_contribution,
        client_period_contribution,
        employee_coverage_cost,
        dependents_coverage_cost,
        employee_total_contribution,
        total_annual_contribution,
        employee_contribution_value,
        employee_max_contribution,
        employee_min_contribution,
        client_total_contribution,
        total_period_contribution,
        employee_age,

        -- Booleans
        is_employee_selected_provider_administered_by_deel,
        is_client_selected_provider_administered_by_deel,
        is_hsa_compatible,
        is_employee_tobacco_user,
        has_employee_disability,
        has_admin_benefit_change,
        is_admin_benefit_change_pre_contract_start_date,
        is_insurer_list_3_months,
        is_insurer_list,
        is_ben_admin,
        is_benefit_mandatory,
        does_allow_dependents, --Rename?
        cover_all, --Rename?
        cover_dependents, --Rename?
        is_benefit_exception,

        -- Timestamps
        end_at,
        offered_at,
        ended_at,
        opted_out_at,
        estimated_opted_out_at,
        created_at,
        updated_at,
        enrolled_at,
        estimated_enrolled_at,
        deleted_at,
        start_at,
        ended_or_opted_out_at,
        benefit_enrollment_window_starts_at,
        benefit_enrollment_window_ends_at,
        first_billing_at,
        coverage_start_at,
        billing_ended_at,
        confirmed_end_date_dd_mm_yyyy,
        eligibility_start_date,
        eligibility_end_date,
        effective_from,
        effective_to

    from main_join

)

select *
from final
