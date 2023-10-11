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
        ba_contract_benefit.first_billing_at
        -- Semi-structured data

    from {{ ref('stg_deel_public__ba_contract_benefits') }} as ba_contract_benefit
    left join {{ ref('stg_deel_public__ba_contract_benefit_offerings') }} as client_selection_mapping
        on client_selection_mapping.ba_contract_benefit_id = ba_contract_benefit.ba_contract_benefit_id
),

ba_benefit_providers as (

    select
        -- IDs
        ba_benefit_provider_id,
        -- Strings
        benefit_type,
        benefit_provider_name,
        country,
        -- Numerics
        billing_period_rule,
        eligibility_rule,
        eligibility_value
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data 

    from {{ ref('stg_deel_public__ba_benefit_providers') }}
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

contract_start_end_date as (

    select
        c.contract_id,
        eor.eor_contract_id,
        c.effective_date, 
        eor.actual_start_date,
        coalesce(c.completion_date, t.end_date, sow.end_date) as contract_end_date --completion date in contracts = end date in termination flows / terminations flows data is not fully historical / sow end date is for fixed contracts 
    from {{ ref('stg_deel_public__contract') }} as c
    left join {{ ref('base_eor_contracts') }} as eor on c.contract_id = eor.contract_id
    left join {{ ref('stg_deel_public_eor__eor_sow') }} as sow on sow.eor_contract_id = eor.eor_contract_id and sow.status = 'active'
    left join {{ ref('stg_deel_eor_experience__termination_flows') }} as t on t.eor_contract_id = eor.eor_contract_id and t.status != 'CANCELLED'
),

final as (

    select
        b.ba_contract_benefit_id,
        b.contract_id,
        b.contract_type,
        b.rejection_reason,
        b.status,
        b.client_selected_provider_id,
        b.client_selected_plan_id,
        csp.benefit_type,
        csp.benefit_provider_name as client_selected_provider_name,
        csp.country as provider_country,
        csp.billing_period_rule as client_selected_provider_billing_period_rule,
        csp.eligibility_rule as client_selected_provider_eligibility_rule,
        csp.eligibility_value as client_selected_provider_eligibility_value,
        cspp.name as client_selected_plan_name,
        cspp.policy_number as client_selected_plan_policy_number, 
        cspp.description as client_selected_plan_description, 
        cspp.price_period as client_selectedplan_price_period, 
        cspp.does_allow_dependents,
        cspp.is_hsa_compatible,
        b.cover_all,
        b.cover_dependents,
        b.employee_selected_provider_id,
        b.employee_selected_plan_id,
        esp.benefit_type as employee_selected_benefit_type,
        esp.benefit_provider_name as employee_selected_provider_name,
        espp.name as employee_selected_plan_name,
        espp.policy_number as employee_selected_plan_policy_number, 
        espp.description as employee_selected_plan_description,
        b.employee_gender,
        b.employee_contribution_type,
        b.contribution_period,
        b.client_contribution_type,
        b.client_contribution_value,
        b.client_min_contribution,
        b.client_max_contribution,
        b.employee_period_contribution,
        b.client_period_contribution,
        b.employee_coverage_cost,
        b.dependents_coverage_cost,
        b.employee_total_contribution,
        b.employee_contribution_value,
        b.employee_max_contribution,
        b.employee_min_contribution,
        b.client_total_contribution,
        b.total_period_contribution,
        b.employee_age,
        b.is_employee_tobacco_user,
        b.has_employee_disability,
        b.ended_at,
        b.created_at,
        b.updated_at,
        b.enrolled_at,
        b.deleted_at,
        iff(b.contract_type = 'EOR', 
        case when row_number() over (partition by b.contract_id, csp.benefit_type order by b.created_at asc) > 1 and b.created_at <= to_timestamp_ntz(csed.actual_start_date) then to_timestamp_ntz(csed.actual_start_date) --if admin change before actual start date
            when row_number() over (partition by b.contract_id, csp.benefit_type order by b.created_at asc) > 1 then b.created_at --if admin change after start date
            when b.created_at >= to_timestamp_ntz(csed.actual_start_date) then b.created_at
            else to_timestamp_ntz(csed.actual_start_date) --take the actual start date from when the original benefit was created 
        end,
        case when b.created_at >= to_timestamp_ntz(csed.effective_date) then b.created_at --logic for GP contracts
            else to_timestamp_ntz(csed.effective_date)
        end) as start_at, 
        coalesce(b.deleted_at, csed.contract_end_date) as end_at,
        case
            when end_at is null or end_at > current_date() then 'Active'
            when end_at <= current_date() then 'Terminated'
            else 'Inactive'
        end as provider_custom_status,
        b.benefit_enrollment_window_starts_at,
        b.benefit_enrollment_window_ends_at,
        b.first_billing_at,
        iff(max(b.deleted_at) over (partition by b.contract_id, csp.benefit_type order by b.created_at asc) is not null, true, false) as has_admin_benefit_change,
        iff(b.deleted_at < to_timestamp_ntz(csed.actual_start_date), true, false) as is_admin_benefit_change_pre_contract_start_date,
        b.offered_through_qle_id,
        b.offered_through_oe_id

    from ba_contract_benefits as b
    left join ba_benefit_providers as csp 
        on csp.ba_benefit_provider_id = b.client_selected_provider_id
    left join ba_benefit_provider_plans as cspp
        on cspp.ba_benefit_provider_plan_id = b.client_selected_plan_id
    left join ba_benefit_providers as esp 
        on esp.ba_benefit_provider_id = b.employee_selected_provider_id
    left join ba_benefit_provider_plans as espp
        on espp.ba_benefit_provider_plan_id = b.employee_selected_plan_id
    inner join contract_start_end_date as csed --using inner join as getting benefits from contracts that are filtered out in staging contracts model e.g. test ones
        on csed.contract_id = b.contract_id
)

select *
from final