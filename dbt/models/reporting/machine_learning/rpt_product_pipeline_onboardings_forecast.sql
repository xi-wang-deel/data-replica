-- rpt_product_pipeline_onboardings_forecast.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily'],
    persist_docs={"relation": true, "columns": true}
) }}

with active_payrolls_month as (
    -- Deel admin for getting current month gp activity on org/country grain
    select
        fgea.organization_id,
        dge.country_code,
        count(
            distinct case
                when not fgea.is_parallel_payroll then fgea.contract_oid
            end
        ) as num_active_contracts,
        count(
            distinct case
                when fgea.is_parallel_payroll then fgea.contract_oid
            end
        ) as num_active_contracts_parallel
    from
        {{ ref('fact_gp_employments_activity') }} as fgea
        left join {{ ref('dim_gp_entities') }} as dge
            on fgea.payroll_legal_entity_id = dge.payroll_legal_entity_id
        left join {{ ref('fact_payroll_cycles') }} as fpc
            on fgea.payroll_event_id = fpc.payroll_event_id
        left join {{ ref('fact_admin_tags') }} as fat
            on fgea.organization_id = fat.organization_id
    where
        fgea.activity_date >= date_trunc('month', current_date())
        and fgea.activity_date < dateadd('month', 1, date_trunc('month', current_date()))
        and (not dge.is_soft_gp_enabled or dge.is_soft_gp_enabled is null)
        and (not dge.has_embedded_payroll_enabled or dge.has_embedded_payroll_enabled is null)
        and (not fat.is_pay_group or fat.is_pay_group is null)
        and fpc.experience_type = 'GP'
    group by all
),

cs_onboarding as (
    select
        co.unique_key as cs_onboarding_key,
        co.success_plan_id,
        co.organization_id,
        co.entity_id,
        co.success_plan_type,
        co.activated_contracts,
        coalesce(co.success_plan_location, co.success_plan_country) as coalesced_success_plan_country,
        coalesce(co.location_code, co.country_code) as coalesced_country_code,
        -- estimated 95% winrate on quantities for onboarding projects
        coalesce(
            co.employees_onboarded,
            co.sales_expected_first_pay_cycle_quantity * 0.95,
            co.sales_expected_total_quantity * 0.95
        ) as coalesced_onboarding_quantity,
        coalesce(
            co.actual_go_live_date_corrected,
            co.current_expected_go_live_date,
            co.sales_expected_go_live_date
        ) as coalesced_go_live_date
    from {{ ref('cs_onboarding') }} as co
    group by all
),

final as (
    select
        co.cs_onboarding_key,
        co.success_plan_id,
        co.organization_id,
        co.entity_id,
        co.success_plan_type,
        co.coalesced_success_plan_country,
        co.coalesced_country_code,
        co.coalesced_onboarding_quantity,
        co.coalesced_go_live_date,

        -- GP specific
        dc.payroll_region,
        dc.payroll_subregion,
        dc.payroll_region_tier,
        apm.num_active_contracts as num_gp_active_contracts,
        apm.num_active_contracts_parallel as num_gp_active_contracts_parallel,

        case
            when co.success_plan_type = 'GP' or co.success_plan_type = 'EOR'
                then
                    case
                        when apm.num_active_contracts > 0 then 0
                        else co.coalesced_onboarding_quantity
                    end
            when (co.coalesced_onboarding_quantity - co.activated_contracts) < 0 then 0
            else co.coalesced_onboarding_quantity - co.activated_contracts
        end as adjusted_quantity,
        case
            when co.success_plan_type = 'GP' or co.success_plan_type = 'EOR'
                then coalesce(adjusted_quantity > 0, false)
            else (co.coalesced_onboarding_quantity > 0 and co.activated_contracts = 0)
        end as is_new_entity
    from cs_onboarding as co
        left join {{ ref('dim_country') }} as dc
            on co.coalesced_success_plan_country = dc.name
        left join active_payrolls_month as apm
            on
                co.coalesced_country_code = apm.country_code
                and co.organization_id = apm.organization_id
)

select *
from
    final
