-- int_ba_benefits.sql

{{ config(
    materialized = "table",
    schema = "deel_public",
    tags = ['hourly', 'eor']
) }}

with ba_contract_benefits as (

    select
    -- IDs
        ba_contract_benefit.ba_contract_benefit_id,
        client_selection_mapping.provider_id as client_selected_provider_id,
        client_selection_mapping.plan_id as client_selected_plan_id,
        ba_contract_benefit.selected_benefit_provider_id as employee_selected_provider_id,
        ba_contract_benefit.selected_benefit_provider_plan_id as employee_selected_plan_id,
        ba_contract_benefit.contract_id,
        ba_contract_benefit.offered_through_qle_id,
        ba_contract_benefit.offered_through_oe_id,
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
        ba_contract_benefit.billing_ended_at
        -- Semi-structured data

    from {{ ref('stg_deel_public__ba_contract_benefits') }} as ba_contract_benefit
        left join {{ ref('stg_deel_public__ba_contract_benefit_offerings') }} as client_selection_mapping
            on ba_contract_benefit.ba_contract_benefit_id = client_selection_mapping.ba_contract_benefit_id
),

ba_benefit_providers as (

    select
        -- IDs
        p.ba_benefit_provider_id,
        p.benefit_id,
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
        price_period,
        -- Booleans
        does_allow_dependents,
        is_hsa_compatible
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from {{ ref('stg_deel_public__ba_benefit_provider_plans') }}
),

ba_benefit_provider_plan_contribution_rules as (

    select
        -- IDs
        ba_benefit_provider_plan_contribution_rule_id,
        benefit_provider_plan_id,
        -- Strings
        coverage_group,
        employee_contribution_type,
        dependent_contribution_type,
        -- Numerics
        employee_contribution_value,
        dependent_contribution_value,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data
    from {{ ref('stg_deel_public__ba_benefit_provider_plan_contribution_rules') }}
    qualify row_number() over (partition by benefit_provider_plan_id order by updated_at desc) = 1
),

contracts as (

    select
        contract.contract_id,
        eor_contract.eor_contract_id,
        contract.effective_date as contract_effective_date,
        eor_contract.actual_start_date,
        eor_contract.status,
        eor_contract.salary_end_date,
        eor_contract.client_sign_sow_at,
        eor_contract.deel_sign_sow_at,
        eor_contract.deel_countersign_ea_at,
        eor_contract.employee_sign_ea_at,
        coalesce(contract.completion_date, termination.end_date, sow_contract.end_date) as contract_end_date,
        org.legal_company_name_clean
    from {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('int_eor_contracts') }} as eor_contract
            on contract.contract_id = eor_contract.contract_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as sow_contract
            on eor_contract.eor_contract_id = sow_contract.eor_contract_id and sow_contract.status = 'active'
        left join {{ ref('stg_deel_eor_experience__termination_flows') }} as termination
            on eor_contract.eor_contract_id = termination.eor_contract_id and termination.status != 'CANCELLED'
        left join {{ ref('base_organization') }} as org
            on eor_contract.organization_id = org.organization_id
),

final as (

    select
        ba_contract_benefits.ba_contract_benefit_id,
        ba_contract_benefits.contract_id,
        iff(contracts.eor_contract_id is not null, 'EOR', ba_contract_benefits.contract_type) as contract_type,
        ba_contract_benefits.rejection_reason,
        ba_contract_benefits.status,
        ba_contract_benefits.client_selected_provider_id,
        ba_contract_benefits.client_selected_plan_id,
        iff(
            contracts.eor_contract_id is not null or ba_contract_benefits.contract_type = 'EOR',
            client_selected_provider.benefit_name,
            client_selected_provider.benefit_type
        ) as benefit_type,
        client_selected_provider.benefit_provider_name as client_selected_provider_name,
        client_selected_provider.is_administered_by_deel as is_client_selected_provider_administered_by_deel,
        client_selected_provider.currency as client_selected_provider_currency,
        client_selected_provider.country as provider_country,
        client_selected_provider.billing_period_rule as client_selected_provider_billing_period_rule,
        client_selected_provider.eligibility_rule as client_selected_provider_eligibility_rule,
        client_selected_provider.eligibility_value as client_selected_provider_eligibility_value,
        client_selected_provider_plan.name as client_selected_plan_name,
        client_selected_provider_plan.policy_number as client_selected_plan_policy_number,
        client_selected_provider_plan.description as client_selected_plan_description,
        client_selected_provider_plan.price_period as client_selected_plan_price_period,
        client_selected_provider_plan.does_allow_dependents,
        client_selected_provider_plan.is_hsa_compatible,
        ba_contract_benefits.cover_all,
        ba_contract_benefits.cover_dependents,
        ba_contract_benefits.employee_selected_provider_id,
        ba_contract_benefits.employee_selected_plan_id,
        iff(
            contracts.eor_contract_id is not null or ba_contract_benefits.contract_type = 'EOR',
            employee_selected_provider.benefit_name,
            employee_selected_provider.benefit_type
        ) as employee_selected_benefit_type,
        employee_selected_provider.benefit_provider_name as employee_selected_provider_name,
        employee_selected_provider.is_administered_by_deel as is_employee_selected_provider_administered_by_deel,
        employee_selected_provider.currency as employee_selected_provider_currency,
        employee_selected_provider_plan.name as employee_selected_plan_name,
        employee_selected_provider_plan.policy_number as employee_selected_plan_policy_number,
        employee_selected_provider_plan.description as employee_selected_plan_description,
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
        ba_benefit_provider_plan_contribution_rules.coverage_group,
        ba_benefit_provider_plan_contribution_rules.employee_contribution_type as client_employee_contribution_type,
        ba_benefit_provider_plan_contribution_rules.dependent_contribution_type as client_dependent_contribution_type,
        ba_benefit_provider_plan_contribution_rules.employee_contribution_value as client_employee_contribution_value,
        ba_benefit_provider_plan_contribution_rules.dependent_contribution_value as client_dependent_contribution_value,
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
                        partition by ba_contract_benefits.contract_id, client_selected_provider.benefit_type, client_selected_provider.benefit_name
                        order by ba_contract_benefits.created_at asc
                    ) > 1
                    and ba_contract_benefits.created_at <= to_timestamp_ntz(contracts.actual_start_date)
                    then to_timestamp_ntz(contracts.actual_start_date) --if admin change before actual start date
                when
                    row_number() over (
                        partition by ba_contract_benefits.contract_id, client_selected_provider.benefit_type, client_selected_provider.benefit_name
                        order by ba_contract_benefits.created_at asc
                    ) > 1
                    then ba_contract_benefits.created_at --if admin change after start date
                when
                    ba_contract_benefits.created_at >= to_timestamp_ntz(contracts.actual_start_date)
                    then ba_contract_benefits.created_at
                else to_timestamp_ntz(contracts.actual_start_date)
            end,
            case --logic for GP contracts
                when
                    ba_contract_benefits.created_at >= to_timestamp_ntz(contracts.contract_effective_date)
                    then ba_contract_benefits.created_at
                else to_timestamp_ntz(contracts.contract_effective_date)
            end
        ) as start_at,
        coalesce(ba_contract_benefits.deleted_at, contracts.contract_end_date) as end_at,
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
                partition by ba_contract_benefits.contract_id, client_selected_provider.benefit_type, client_selected_provider.benefit_name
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
                and contracts.salary_end_date >= current_date() - interval '3 month'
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
                and contracts.salary_end_date >= current_date()
            )
        )
        and contracts.client_sign_sow_at is not null
        and contracts.deel_sign_sow_at is not null
        and contracts.deel_countersign_ea_at is not null
        and contracts.employee_sign_ea_at is not null
            as is_insurer_list
    from ba_contract_benefits
        left join ba_benefit_providers as client_selected_provider
            on ba_contract_benefits.client_selected_provider_id = client_selected_provider.ba_benefit_provider_id
        left join ba_benefit_provider_plans as client_selected_provider_plan
            on ba_contract_benefits.client_selected_plan_id = client_selected_provider_plan.ba_benefit_provider_plan_id
        left join ba_benefit_providers as employee_selected_provider
            on ba_contract_benefits.employee_selected_provider_id = employee_selected_provider.ba_benefit_provider_id
        left join ba_benefit_provider_plans as employee_selected_provider_plan
            on ba_contract_benefits.employee_selected_plan_id = employee_selected_provider_plan.ba_benefit_provider_plan_id
        inner join contracts
        --using inner join as getting benefits from contracts that are filtered out in staging contracts model e.g. test ones
            on ba_contract_benefits.contract_id = contracts.contract_id
        left join ba_benefit_provider_plan_contribution_rules
            on ba_contract_benefits.employee_selected_plan_id = ba_benefit_provider_plan_contribution_rules.benefit_provider_plan_id
)

select *
from final
