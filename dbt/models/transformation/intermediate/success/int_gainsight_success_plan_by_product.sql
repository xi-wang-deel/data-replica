-- int_gainsight_success_plan_by_product.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    tags = ['gainsight']
  )
}}

with success_plan as (
    select *
    from {{ ref('int_gainsight_success_plan') }}
),

unpivot_by_product as (
    select
        success_plan_id,
        'gp' as product,
        sales_expected_total_quantity_gp as sales_expected_total_quantity,
        employees_onboarded_gp as employees_onboarded,
        sales_price_cpq_gp as sales_price_cpq
    from success_plan

    union all

    select
        success_plan_id,
        'eor' as product,
        sales_expected_total_quantity_eor as sales_expected_total_quantity,
        employees_onboarded_eor as employees_onboarded,
        sales_price_cpq_eor as sales_price_cpq
    from success_plan

    union all

    select
        success_plan_id,
        'hris' as product,
        sales_expected_total_quantity_hris as sales_expected_total_quantity,
        employees_onboarded_hris as employees_onboarded,
        sales_price_cpq_hris as sales_price_cpq
    from success_plan

    union all

    select
        success_plan_id,
        'ic' as product,
        sales_expected_total_quantity_ic as sales_expected_total_quantity,
        employees_onboarded_ic as employees_onboarded,
        sales_price_cpq_ic as sales_price_cpq
    from success_plan

    union all

    select
        success_plan_id,
        'shield' as product,
        sales_expected_total_quantity_shield as sales_expected_total_quantity,
        employees_onboarded_shield as employees_onboarded,
        sales_price_cpq_shield as sales_price_cpq
    from success_plan

    union all

    select
        success_plan_id,
        'peo' as product,
        sales_expected_total_quantity_peo as sales_expected_total_quantity,
        employees_onboarded_peo as employees_onboarded,
        sales_price_cpq_peo as sales_price_cpq
    from success_plan

    union all

    select
        success_plan_id,
        'usp' as product,
        sales_expected_total_quantity_usp as sales_expected_total_quantity,
        employees_onboarded_usp as employees_onboarded,
        sales_price_cpq_usp as sales_price_cpq
    from success_plan
),

existing_products as (

    select *
    from unpivot_by_product
    where coalesce(sales_expected_total_quantity, employees_onboarded, sales_price_cpq) is not null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['success_plan.success_plan_id', 'products.product']) }} as unique_key,
        success_plan.success_plan_id,
        success_plan.gs_creator_id,
        success_plan.gs_owner_id,
        success_plan.sf_owner_id,
        success_plan.gs_manager_id,
        success_plan.success_plan_type_id,
        success_plan.gs_company_id,
        success_plan.organization_id,
        success_plan.sf_account_id,
        success_plan.entity_id,
        success_plan.relationship_id,
        success_plan.status_id,
        success_plan.sf_opportunity_id,

        -- Strings
        success_plan.success_plan_name,
        success_plan.success_plan_country,
        success_plan.country_code,
        success_plan.success_plan_type,
        success_plan.success_plan_status,
        success_plan.current_status,
        success_plan.entity_name,
        success_plan.success_plan_url,
        success_plan.prmpim_email,
        success_plan.prm_1_email,
        success_plan.prm_2_email,
        success_plan.pim_1_email,
        success_plan.pim_2_email,
        success_plan.owner_email,
        success_plan.owner_name,
        success_plan.manager_email,
        success_plan.manager_name,
        products.product,

        -- Numbers
        success_plan.objective_closed_won,
        success_plan.objective_open,
        success_plan.objective_closed_lost,
        success_plan.objective_total,
        success_plan.task_open,
        success_plan.task_closed,
        success_plan.percent_complete,
        success_plan.days_onboarding_delay,
        success_plan.days_onboarding_completion,
        products.sales_expected_total_quantity,
        products.employees_onboarded,
        products.sales_price_cpq,

        -- Booleans
        success_plan.is_created,
        success_plan.is_open,
        success_plan.is_due,
        success_plan.is_overdue,
        success_plan.is_cancelled,
        success_plan.is_closed,
        success_plan.is_onboarding_delayed,

        -- Timestamps
        success_plan.start_date,
        success_plan.actual_start_date,
        success_plan.due_date,
        success_plan.created_date,
        success_plan.cancelled_date,
        success_plan.closed_date,
        success_plan.actual_go_live_date,
        success_plan.planned_go_live_date,

        -- Timestamps
        success_plan.created_at,
        success_plan.updated_at,
        success_plan._fivetran_synced

    from
        success_plan as success_plan
        left join existing_products as products
            on success_plan.success_plan_id = products.success_plan_id
)

select *
from final
