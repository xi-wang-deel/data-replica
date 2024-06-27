-- cs_onboarding.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily']
  )
}}

with success_plan as (
    select *
    from {{ ref('int_gainsight_success_plan_by_product') }}
    where
        created_date >= '2024-01-01' -- The date since gainsight success plans are synced with salesforce sales opportunities
        and sf_opportunity_id is not null -- Keeping only success plans with assigned sales opportunities. (Requirement for onboarding SPs, setup by the CS team)
),
--------------------

-- Contract specific CTEs

contracts_activity as (
    select
        contract_id,
        organization_id,
        client_legal_entity_id,
        case
            when
                contract_type_main = 'ic'
                and is_shielded = true
                then 'shield'
            when is_usp_embedded_contract = true
                then 'usp'
            else contract_type_main
        end as contract_type_main,
        country,
        activated_at::date as activated_date
    from {{ ref('int_contracts') }}
    where activated_at::date >= '2024-01-01'
),

success_plan_enriched_by_contract as (
    select
        success_plan.*,
        count(distinct contracts.contract_id) as activated_contracts

    from
        success_plan as success_plan
        left join contracts_activity as contracts
            on
                success_plan.organization_id = contracts.organization_id
                and contracts.activated_date between success_plan.actual_start_date and coalesce(success_plan.closed_date, current_date)
                and (
                    (
                        lower(success_plan.product) = 'gp'
                        and success_plan.country_code = contracts.country
                        and success_plan.product = contracts.contract_type_main
                    )
                    or
                    (
                        lower(success_plan.product) != 'gp'
                        and success_plan.product = contracts.contract_type_main
                    )
                )
    group by all
),

final as (
    select
        --IDs
        unique_key,
        success_plan_id,
        gs_creator_id,
        sf_owner_id,
        gs_owner_id,
        gs_manager_id,
        success_plan_type_id,
        gs_company_id,
        organization_id,
        sf_account_id,
        entity_id,
        status_id,
        sf_opportunity_id,

        -- Strings
        success_plan_name,
        success_plan_country,
        country_code,
        success_plan_type,
        success_plan_status,
        current_status,
        entity_name,
        success_plan_url,
        prmpim_email,
        prm_1_email,
        prm_2_email,
        pim_1_email,
        pim_2_email,
        onboarding_journey,
        obm_pulse,
        owner_email,
        owner_name,
        manager_email,
        manager_name,
        product,

        -- Numbers
        sales_expected_total_quantity,
        sales_expected_first_pay_cycle_quantity,
        employees_onboarded,
        sales_price_cpq,
        activated_contracts,
        initial_mrr_sales,
        initial_mrr_obm,
        activated_contracts * sales_price_cpq as realized_mrr,
        days_onboarding_completion,
        percent_complete,

        -- Booleans
        is_created,
        is_open,
        is_due,
        is_overdue,
        is_cancelled,
        is_closed,
        is_onboarding_delayed,
        is_high_potential_account,

        -- Dates
        start_date,
        actual_start_date,
        due_date,
        created_date,
        cancelled_date,
        closed_date,
        actual_go_live_date,
        planned_go_live_date,
        target_first_payment_date,
        expected_first_payroll_start_date,

        -- Timestamps
        created_at,
        updated_at

    from success_plan_enriched_by_contract
)

select *
from final
