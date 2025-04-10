-- int_ba_benefits

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with ba_contract_benefits_pre_filter as (

    select
    -- IDs
        ba_contract_benefit.ba_contract_benefit_id,
        csm.provider_id as client_selected_provider_id,
        csm.plan_id as client_selected_plan_id,
        csm.ended_at as offering_ended_at,
        ba_contract_benefit.selected_benefit_provider_id as employee_selected_provider_id,
        ba_contract_benefit.selected_benefit_provider_plan_id as employee_selected_plan_id,
        ba_contract_benefit.contract_id,
        ba_contract_benefit.offered_through_qle_id,
        ba_contract_benefit.offered_through_oe_id,
        ba_contract_benefit.benefit_id,
        ba_contract_benefit.event_id,

        -- To-do: Change this to use event_id when the field is ready and reliable
        {{ dbt_utils.generate_surrogate_key([
            'ba_contract_benefit.contract_id',
            'ba_contract_benefit.benefit_id',
            "case
                when ba_contract_benefit.contract_type = 'EOR' then csm.offered_at::string
                else ba_contract_benefit.offered_through_oe_id::string
            end"
        ]) }} as enrollment_id,

        -- Strings
        ba_contract_benefit.contract_type,
        ba_contract_benefit.rejection_reason,
        ba_contract_benefit.status,
        ba_contract_benefit.employee_gender,
        ba_contract_benefit.employee_contribution_type,
        ba_contract_benefit.contribution_period,
        ba_contract_benefit.client_contribution_type,
        -- Numerics
        ba_contract_benefit.client_contribution_value,
        ba_contract_benefit.client_min_contribution,
        ba_contract_benefit.client_max_contribution,
        ba_contract_benefit.employee_period_contribution,
        ba_contract_benefit.client_period_contribution,
        ba_contract_benefit.employee_coverage_cost,
        ba_contract_benefit.dependents_coverage_cost,
        ba_contract_benefit.employee_total_contribution,
        ba_contract_benefit.employee_contribution_value,
        ba_contract_benefit.employee_max_contribution,
        ba_contract_benefit.employee_min_contribution,
        ba_contract_benefit.client_total_contribution,
        ba_contract_benefit.employee_age,
        ba_contract_benefit.employee_period_contribution + ba_contract_benefit.client_period_contribution as total_period_contribution,
        -- Booleans
        ba_contract_benefit.is_employee_tobacco_user,
        ba_contract_benefit.has_employee_disability,
        ba_contract_benefit.cover_all,
        ba_contract_benefit.cover_dependents,
        -- Dates
        -- Timestamps
        ba_contract_benefit.ended_at,
        ba_contract_benefit.created_at,
        ba_contract_benefit.updated_at,
        ba_contract_benefit.enrolled_at,
        ba_contract_benefit.deleted_at,
        ba_contract_benefit.benefit_enrollment_window_starts_at,
        ba_contract_benefit.benefit_enrollment_window_ends_at,
        ba_contract_benefit.first_billing_at,
        ba_contract_benefit.coverage_start_at,
        ba_contract_benefit.billing_ended_at,
        csm.offered_at,
        ba_contract_benefit.effective_from,
        ba_contract_benefit.effective_to,
        row_number() over (
            partition by enrollment_id
            order by ba_contract_benefit.effective_from desc, ba_contract_benefit.effective_to desc nulls first
        ) as event_rn -- Row number not considering employee-selected provider. This will be used to filter null cases before enrollment.

        -- Semi-structured data
    from {{ ref('stg_deel_public__ba_contract_benefits') }} as ba_contract_benefit
        left join {{ ref('stg_deel_public__ba_contract_benefit_offerings') }} as csm
            on ba_contract_benefit.ba_contract_benefit_id = csm.ba_contract_benefit_id
    -- Use this qualify to work-around a recent re-factor by Benefits engineers, where the ba_contract_benefit_id for a single enrollment
    -- changes as details (e.g. status) also change. A single enrollment can be identified with contract_id, benefit_id, coverage_start_at
    qualify row_number() over (
        partition by
            enrollment_id,
            ba_contract_benefit.selected_benefit_provider_id,
            ba_contract_benefit.selected_benefit_provider_plan_id
        order by ba_contract_benefit.effective_from desc, ba_contract_benefit.effective_to desc nulls first
    ) = 1

),

ba_contract_benefits as (

    select main.*
    from ba_contract_benefits_pre_filter as main
    left join ba_contract_benefits_pre_filter as latest_record
    on main.enrollment_id = latest_record.enrollment_id
    and latest_record.event_rn = 1
    where not (
        main.employee_selected_provider_id is null
        and latest_record.employee_selected_provider_id is not null
        and main.status not in ('ENROLLED', 'NOT_ENROLLED')
    )

),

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

    from {{ ref('stg_deel_public__ba_benefit_providers') }} as p
        left join {{ ref('stg_deel_public__benefits') }} as b
            on p.benefit_id = b.benefit_id

),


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
    from {{ ref('stg_deel_public__ba_benefit_provider_plans') }}
),

time_tracking as (

    select
        contract_oid,
        schedule_employment_type,
        work_hours_per_week
    from {{ ref('int_deel_time_tracking_new') }}
    qualify row_number() over (partition by contract_oid order by schedule_created_at desc) = 1

),

contracts as (

    select
        contract.contract_id,
        eor_contract.eor_contract_id,
        contract.effective_date as contract_effective_date,
        mile.first_work_date as actual_start_date,
        contract.status,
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
        left join {{ ref('base_organization') }} as org
            on ref.organization_id = org.organization_id
        left join time_tracking as tt
            on contract.contract_oid = tt.contract_oid
),

final as (

    select
        ba_contract_benefits.ba_contract_benefit_id,
        ba_contract_benefits.contract_id,
        iff(contracts.eor_contract_id is not null, 'EOR', ba_contract_benefits.contract_type) as contract_type,
        ba_contract_benefits.rejection_reason,
        case
            when ba_contract_benefits.status = 'ENROLLED' and ba_contract_benefits.effective_to is not null then 'NOT_ENROLLED'
            else ba_contract_benefits.status
        end as status,
        ba_contract_benefits.client_selected_provider_id,
        ba_contract_benefits.client_selected_plan_id,
        ba_contract_benefits.event_id,
        ba_contract_benefits.benefit_id,
        ba_contract_benefits.offered_at,
        ba_contract_benefits.enrollment_id,
        iff(
            contracts.eor_contract_id is not null or ba_contract_benefits.contract_type = 'EOR',
            csp.benefit_name,
            csp.benefit_type
        ) as benefit_type,
        csp.benefit_provider_name as client_selected_provider_name,
        csp.is_administered_by_deel as is_client_selected_provider_administered_by_deel,
        csp.currency as client_selected_provider_currency,
        csp.country as provider_country,
        csp.billing_period_rule as client_selected_provider_billing_period_rule,
        csp.eligibility_rule as client_selected_provider_eligibility_rule,
        csp.eligibility_value as client_selected_provider_eligibility_value,
        csp_plan.name as client_selected_plan_name,
        csp_plan.policy_number as client_selected_plan_policy_number,
        csp_plan.description as client_selected_plan_description,
        csp_plan.does_allow_dependents,
        csp_plan.is_hsa_compatible,
        ba_contract_benefits.cover_all,
        ba_contract_benefits.cover_dependents,
        ba_contract_benefits.employee_selected_provider_id,
        ba_contract_benefits.employee_selected_plan_id,
        iff(
            contracts.eor_contract_id is not null or ba_contract_benefits.contract_type = 'EOR',
            esp.benefit_name,
            esp.benefit_type
        ) as employee_selected_benefit_type,
        esp.benefit_provider_name as employee_selected_provider_name,
        esp.is_administered_by_deel as is_employee_selected_provider_administered_by_deel,
        esp.currency as employee_selected_provider_currency,
        esp_plan.name as employee_selected_plan_name,
        esp_plan.policy_number as employee_selected_plan_policy_number,
        esp_plan.description as employee_selected_plan_description,
        ba_contract_benefits.employee_gender,
        ba_contract_benefits.employee_contribution_type,
        ba_contract_benefits.contribution_period,
        ba_contract_benefits.client_contribution_type,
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

        -- To-do: Properly deprecate these fields, including Looker dimensions
        null as coverage_group,
        null as client_employee_contribution_type,
        null as client_dependent_contribution_type,
        null as client_employee_contribution_value,
        null as client_dependent_contribution_value,

        ba_contract_benefits.employee_age,
        ba_contract_benefits.is_employee_tobacco_user,
        ba_contract_benefits.has_employee_disability,
        ba_contract_benefits.ended_at,
        ba_contract_benefits.created_at,
        ba_contract_benefits.updated_at,
        ba_contract_benefits.enrolled_at,
        ba_contract_benefits.deleted_at,
        iff(
            ba_contract_benefits.contract_type = 'EOR' or contracts.eor_contract_id is not null,
            case
                when
                    row_number() over (
                        partition by ba_contract_benefits.contract_id, csp.benefit_type, csp.benefit_name
                        order by ba_contract_benefits.offered_at asc
                    ) > 1
                    and ba_contract_benefits.offered_at <= to_timestamp_ntz(contracts.actual_start_date)
                    then to_timestamp_ntz(contracts.actual_start_date) --if admin change before actual start date
                when
                    row_number() over (
                        partition by ba_contract_benefits.contract_id, csp.benefit_type, csp.benefit_name
                        order by ba_contract_benefits.offered_at asc
                    ) > 1
                    then ba_contract_benefits.offered_at --if admin change after start date
                when
                    ba_contract_benefits.offered_at >= to_timestamp_ntz(contracts.actual_start_date)
                    then ba_contract_benefits.offered_at
                else to_timestamp_ntz(contracts.actual_start_date)
            end,
            case --logic for GP contracts
                when
                    ba_contract_benefits.offered_at >= to_timestamp_ntz(contracts.contract_effective_date)
                    then ba_contract_benefits.offered_at
                else to_timestamp_ntz(contracts.contract_effective_date)
            end
        ) as start_at,
        least_ignore_nulls(ba_contract_benefits.offering_ended_at, ba_contract_benefits.effective_to, contracts.contract_end_date) as end_at,
        least_ignore_nulls(
            ba_contract_benefits.offering_ended_at, ba_contract_benefits.effective_to, contracts.contract_end_date, ba_contract_benefits.ended_at
        ) as ended_or_opted_out_at,
        to_char(contracts.actual_start_date, 'DD-MM-YYYY') as confirmed_end_date_dd_mm_yyyy,
        case
            when end_at is null or end_at > current_date() then 'Active'
            when end_at <= current_date() then 'Terminated'
            else 'Inactive'
        end as provider_custom_status,
        ba_contract_benefits.benefit_enrollment_window_starts_at,
        ba_contract_benefits.benefit_enrollment_window_ends_at,
        ba_contract_benefits.first_billing_at,
        ba_contract_benefits.coverage_start_at,
        ba_contract_benefits.billing_ended_at,
        iff(
            max(ba_contract_benefits.deleted_at) over (
                partition by ba_contract_benefits.contract_id, csp.benefit_type, csp.benefit_name
                order by ba_contract_benefits.created_at asc
            ) is not null, true, false
        ) as has_admin_benefit_change,
        iff(
            ba_contract_benefits.deleted_at < to_timestamp_ntz(contracts.actual_start_date), true, false
        ) as is_admin_benefit_change_pre_contract_start_date,
        ba_contract_benefits.offered_through_qle_id,
        concat(coalesce(contracts.legal_company_name_clean, ''), ' - ', coalesce(split_part(client_selected_plan_name, ' ', 1), ''))
            as benefit_class,
        ba_contract_benefits.offered_through_oe_id,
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
            as is_insurer_list_3_months,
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
            as is_insurer_list,

        coalesce(
            ba_contract_benefits.contract_type != 'EOR'
            or csp.is_administered_by_deel = true
            or esp.is_administered_by_deel = true, false
        ) as is_ben_admin,

        case
            when date_part(day, start_at) = 1 then start_at::date
            else date_trunc(month, dateadd(month, 1, start_at))::date
        end as eligibility_start_date,
        last_day(least_ignore_nulls(ba_contract_benefits.offering_ended_at, contracts.contract_end_date), month)::date as eligibility_end_date,

        -- If both participation fields are null, keep this boolean as null
        case
            when cbs.participation is null and ebs.participation is null then null
            when cbs.participation = 'MANDATORY' then true
            when ebs.participation = 'MANDATORY' then true
            else false
        end as is_benefit_mandatory,
        cbs.participation,
        ebs.participation as employee_participation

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
)

select *
from final
