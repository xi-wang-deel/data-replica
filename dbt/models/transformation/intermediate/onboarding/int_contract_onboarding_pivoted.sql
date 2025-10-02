-- int_contract_onboarding_pivoted.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = 'contract_oid',
    tags = ['hourly', 'onboarding']
  )
}}

{% set steps = dbt_utils.get_column_values(
        table=ref('int_contract_checklist_onboarding_steps'),
        column='current_step',
        default=['None']
) %}

{% set checklist_types = dbt_utils.get_column_values(
        table=ref('int_contract_checklist_onboarding_steps'),
        column='checklist_type',
        default=['None']
) %}

with entity_data as (
    select
        entity.external_public_id as contract_oid,
        entity.entity_id,
        entity.type as profile_type
    from {{ ref('stg_deel_onboarding__entities') }} as entity
    where lower(entity.type) = 'contract'
),

contract_milestones as (
    select
        contract_oid,
        invitation_date as invitation_sent_at
    from {{ ref('int_contracts') }}
    where
        invitation_date <= current_date
        and status not in ('cancelled', 'rejected', 'user_cancelled')
),

base_steps as (
    select
        product.product_slug as checklist_type,
        entity_data.contract_oid,
        step.completed_at as step_completed_at,
        de_step.is_dismissible,
        checklist.created_at
    from {{ ref('stg_deel_onboarding__checklists') }} as checklist
        inner join {{ ref('stg_deel_onboarding__active_products') }} as active_product
            on checklist.active_product_id = active_product.active_product_id
        inner join {{ ref('stg_deel_onboarding__products') }} as product
            on active_product.product_id = product.product_id
        inner join entity_data
            on checklist.entity_id = entity_data.entity_id
        inner join {{ ref('stg_deel_onboarding__steps') }} as step
            on checklist.checklist_id = step.checklist_id
        inner join {{ ref('stg_deel_onboarding__default_steps') }} as de_step
            on step.default_step_id = de_step.default_step_id
    where step.visible
    -- filtering out instances of steps with no completion date when there is a duplicate with a completion date
    qualify rank() over (
        partition by entity_data.contract_oid, product.product_slug
        order by checklist.created_at desc
    ) = 1
),

steps_completed as ( -- getting the count of mandatory total steps and completed steps for each organization
    select
        checklist_type,
        contract_oid,
        count(case
            when not is_dismissible then 1
        end) as total_steps,
        count(case
            when step_completed_at is not null and not is_dismissible then 1
        end) as completed_steps,
        max(case
            when not is_dismissible then step_completed_at
        end) as onboarding_completed_at
    from base_steps
    group by checklist_type, contract_oid
),

completed_checklists as ( -- getting the completed mandatory checklists for each organization
    select
        checklist_type,
        contract_oid,
        onboarding_completed_at
    from steps_completed
    where completed_steps >= total_steps
),

pivot_checklist_completions as (
    select
        contract_oid,
        {% for checklist_type in checklist_types %}
            max(case when checklist_type = '{{ checklist_type }}' then onboarding_completed_at end) as {{ checklist_type }}_completed_at
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from completed_checklists
    group by contract_oid
),

pivot_steps as (
    select
        contract_oid,
        contract_created_at,
        profile_type,
        -- if at least one of the steps was migrated, the whole contract was migrated
        boolor_agg(is_migrated) as is_migrated,
        {% for step in steps %}
            max(case when current_step = '{{ step }}' then current_step_completed_at end) as {{ step }}_step_at,
        {% endfor %}
        {% for step in steps %}
            {{ step }}_step_at is not null as is_{{ step }}_step_completed
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from
        {{ ref('int_contract_checklist_onboarding_steps') }}
    group by
        contract_oid, contract_created_at, profile_type
),

-- Get contracts with invitations that don't have onboarding data
invitation_only_contracts as (
    select
        contract_milestones.contract_oid,
        entity_data.profile_type,
        entity_data.entity_id,
        contract_milestones.invitation_sent_at
    from contract_milestones
        left join entity_data
            on contract_milestones.contract_oid = entity_data.contract_oid
        left join pivot_steps
            on contract_milestones.contract_oid = pivot_steps.contract_oid
    where
        pivot_steps.contract_oid is null  -- Only contracts without onboarding data
),

-- Combine existing contracts with onboarding data + new invitation-only contracts
all_contracts as (
    select
        pivot_steps.contract_oid,
        pivot_steps.profile_type,
        pivot_steps.contract_created_at,
        pivot_steps.is_migrated,
        contract_milestones.invitation_sent_at
    from pivot_steps
        left join contract_milestones
            on pivot_steps.contract_oid = contract_milestones.contract_oid

    union all

    select
        invitation_only_contracts.contract_oid,
        invitation_only_contracts.profile_type,
        null as contract_created_at,
        null as is_migrated,
        invitation_only_contracts.invitation_sent_at
    from invitation_only_contracts
),

pre_final as (
    select
        all_contracts.contract_oid,
        all_contracts.profile_type,
        all_contracts.contract_created_at,
        all_contracts.is_migrated,
        all_contracts.invitation_sent_at,
        {% for checklist_type in checklist_types %}
            pivot_checklist_completions.{{ checklist_type }}_completed_at,
        {% endfor %}
        {% for checklist_type in checklist_types %}
            pivot_checklist_completions.{{ checklist_type }}_completed_at is not null as is_{{ checklist_type }}_completed,
        {% endfor %}
        {% for step in steps %}
            pivot_steps.{{ step }}_step_at,
        {% endfor %}
        {% for step in steps %}
            pivot_steps.is_{{ step }}_step_completed
        {% if not loop.last %}, {% endif %}
        {% endfor %}
    from all_contracts
        left join pivot_steps
            on all_contracts.contract_oid = pivot_steps.contract_oid
        left join pivot_checklist_completions
            on all_contracts.contract_oid = pivot_checklist_completions.contract_oid
),

final as (
    select
        contract_oid,
        profile_type,
        contract_created_at,
        is_migrated,
        invitation_sent_at,
        coalesce(contractor_onboarding_completed_at, hris_direct_employee_onboarding_completed_at, peo_employee_onboarding_completed_at)
            as onboarding_completed_at,
        contractor_onboarding_completed_at,
        hris_direct_employee_onboarding_completed_at,
        peo_employee_onboarding_completed_at,
        is_contractor_onboarding_completed
        or is_hris_direct_employee_onboarding_completed
        or is_peo_employee_onboarding_completed as is_onboarding_completed,
        is_contractor_onboarding_completed,
        is_hris_direct_employee_onboarding_completed,
        is_peo_employee_onboarding_completed,
        contractor_sign_up_to_deel_step_at,
        contractor_sign_your_contract_step_at,
        contractor_verify_your_identity_step_at,
        contractor_upload_compliance_documents_step_at,
        contractor_submit_additional_details_step_at,
        contractor_sign_contractor_wallet_agreement_step_at,
        contractor_create_a_contract_step_at,
        contractor_verify_your_shareholders_step_at,
        hris_direct_employee_create_employee_account_step_at,
        hris_direct_employee_submit_additional_details_step_at,
        hris_direct_employee_upload_required_compliance_documents_step_at,
        hris_direct_employee_onboarding_todos_step_at,
        hris_direct_employee_complete_custom_fields_step_at,
        hris_direct_employee_identity_verification_step_at,
        hris_direct_employee_sign_your_agreement_step_at,
        contractor_complete_custom_fields_step_at,
        contractor_complete_your_background_check_step_at,
        contractor_onboarding_todos_step_at,
        peo_employee_upload_required_compliance_documents_step_at,
        peo_employee_submit_additional_details_step_at,
        peo_employee_create_employee_account_step_at,
        peo_employee_add_bank_details_step_at,
        peo_employee_onboarding_todos_step_at,
        is_contractor_sign_up_to_deel_step_completed,
        is_contractor_sign_your_contract_step_completed,
        is_contractor_verify_your_identity_step_completed,
        is_contractor_upload_compliance_documents_step_completed,
        is_contractor_submit_additional_details_step_completed,
        is_contractor_sign_contractor_wallet_agreement_step_completed,
        is_contractor_create_a_contract_step_completed,
        is_contractor_verify_your_shareholders_step_completed,
        is_hris_direct_employee_create_employee_account_step_completed,
        is_hris_direct_employee_submit_additional_details_step_completed,
        is_hris_direct_employee_upload_required_compliance_documents_step_completed,
        is_hris_direct_employee_onboarding_todos_step_completed,
        is_hris_direct_employee_complete_custom_fields_step_completed,
        is_hris_direct_employee_sign_your_agreement_step_completed,
        is_hris_direct_employee_identity_verification_step_completed,
        is_contractor_complete_custom_fields_step_completed,
        is_contractor_complete_your_background_check_step_completed,
        is_contractor_onboarding_todos_step_completed,
        is_peo_employee_upload_required_compliance_documents_step_completed,
        is_peo_employee_submit_additional_details_step_completed,
        is_peo_employee_create_employee_account_step_completed,
        is_peo_employee_add_bank_details_step_completed,
        is_peo_employee_onboarding_todos_step_completed,
        case
            when contract_created_at is not null
                then
                    datediff(
                        minute,
                        contract_created_at,
                        coalesce(
                            contractor_onboarding_completed_at, hris_direct_employee_onboarding_completed_at, peo_employee_onboarding_completed_at
                        )
                    )
        end as minutes_in_onboarding,
        case
            when contractor_sign_up_to_deel_step_at < invitation_sent_at then null
            else datediff(
                minute,
                invitation_sent_at,
                contractor_sign_up_to_deel_step_at
            )
        end as invitation_to_signup_minutes, -- exclude cases where signup happened before invitation
        case
            when
                coalesce(contractor_onboarding_completed_at, hris_direct_employee_onboarding_completed_at, peo_employee_onboarding_completed_at)
                < invitation_sent_at
                then null
            else datediff(
                minute,
                invitation_sent_at,
                coalesce(contractor_onboarding_completed_at, hris_direct_employee_onboarding_completed_at, peo_employee_onboarding_completed_at)
            )
        end as invitation_to_onboarding_completed_minutes -- exclude cases where onboarding happened before invitation
    from pre_final
)

select *
from final
