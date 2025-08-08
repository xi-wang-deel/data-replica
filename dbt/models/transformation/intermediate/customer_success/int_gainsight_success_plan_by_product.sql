-- int_gainsight_success_plan_by_product.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['gainsight']
  )
}}

with success_plan as (
    select *
    from {{ ref('int_gainsight_success_plan') }}
),

unpivot_by_product as (

    {% set product = ["gp", "eor", "hris", "ic", "shield", "peo", "usp"] %}
    {% for field in product %}

        select
            success_plan_id,
            '{{ field }}' as product,
            sales_expected_total_quantity_{{ field }} as sales_expected_total_quantity,
            obm_expected_first_pay_cycle_quantity_{{ field }} as obm_expected_first_pay_cycle_quantity,
            sales_price_cpq_{{ field }} as sales_price_cpq,
            sales_expected_first_pay_cycle_quantity_{{ field }} as sales_expected_first_pay_cycle_quantity
        from success_plan

        {% if not loop.last -%} union all {%- endif %}
    {% endfor %}

),

existing_products as (

    select *
    from unpivot_by_product
    where coalesce(sales_expected_total_quantity, obm_expected_first_pay_cycle_quantity, sales_price_cpq) is not null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['success_plan.success_plan_id', 'products.product']) }} as unique_key,
        success_plan.success_plan_id,
        success_plan.gs_creator_id,
        success_plan.sf_owner_id,
        success_plan.gs_owner_id,
        success_plan.pim_id,
        success_plan.gs_manager_id,
        success_plan.success_plan_type_id,
        success_plan.gs_company_id,
        success_plan.organization_id,
        success_plan.sf_account_id,
        success_plan.entity_id,
        success_plan.relationship_id,
        success_plan.status_id,
        success_plan.sf_opportunity_id,
        success_plan.cor_opportunity_line_item_id,
        success_plan.eor_opportunity_line_item_id,
        success_plan.gp_opportunity_line_item_id,
        success_plan.ic_opportunity_line_item_id,
        success_plan.peo_opportunity_line_item_id,
        success_plan.usp_opportunity_line_item_id,
        success_plan.onboarding_project_id,

        -- Strings
        success_plan.success_plan_name,
        success_plan.success_plan_country,
        success_plan.country_code,
        success_plan.success_plan_location,
        success_plan.location_code,
        success_plan.success_plan_type,
        success_plan.success_plan_status,
        success_plan.entity_name,
        success_plan.success_plan_url,
        success_plan.prmpim_email,
        success_plan.prm_1_email,
        success_plan.prm_2_email,
        success_plan.pim_1_email,
        success_plan.pim_2_email,
        success_plan.onboarding_journey,
        success_plan.obm_pulse,
        success_plan.owner_email,
        success_plan.owner_name,
        success_plan.manager_email,
        success_plan.manager_name,
        success_plan.pim_email,
        success_plan.pim_name,
        success_plan.pim_manager_email,
        success_plan.pim_manager_name,
        /*
         * For success plans that have values in the product-specific measures, the relevant information can be extracted
         * from the product-specific fields, such as sales_price_cpq_peo.
         *
         * For the remaining success plans, the product can be enhanced based on the success plan type,
         * which enables the identification of products such as GP, HRIS, and USP.
         */
        case
            when coalesce(products.product, lower(success_plan.success_plan_type)) = 'embedded payroll'
                then 'usp'
            else coalesce(products.product, lower(success_plan.success_plan_type))
        end as product,
        success_plan.onboarding_project_name,
        success_plan.kickoff_status,
        success_plan.payroll_activation_status,
        success_plan.payroll_discovery_call_status,
        success_plan.onboarding_status,
        success_plan.document_submission_status,
        success_plan.deposit_payment_status,
        success_plan.pay_pro_setup,
        success_plan.review_benefits_requirements,
        success_plan.future_benefits_deduction_alignment,
        success_plan.benefits_deduction_setup_status,
        success_plan.ytdparallel_data_review_status,
        success_plan.state_and_local_registration_status,
        success_plan.deel_training_status,
        success_plan.pim_first_payroll_status,
        success_plan.onboarding_internal_handover_status,
        success_plan.employees_onboarding_status,
        success_plan.monday_com_board,
        
        -- Numbers
        products.sales_expected_total_quantity,
        products.sales_expected_first_pay_cycle_quantity,
        products.obm_expected_first_pay_cycle_quantity,
        products.sales_price_cpq,
        success_plan.initial_mrr_sales,
        products.obm_expected_first_pay_cycle_quantity * products.sales_price_cpq as obm_expected_first_pay_cycle_mrr,
        success_plan.onboarding_complexity_score,
        success_plan.hours_system_sync,
        success_plan.days_obm_assigned_to_in_progress,
        success_plan.target_gld_delta,
        success_plan.days_onboarding_closure,
        success_plan.objective_closed_won,
        success_plan.objective_open,
        success_plan.objective_closed_lost,
        success_plan.objective_total,
        success_plan.task_open,
        success_plan.task_closed,
        success_plan.complexity_index,
        success_plan.count_parallel_runs,

        -- Booleans
        success_plan.is_created,
        success_plan.is_open,
        success_plan.is_cancelled,
        success_plan.is_closed,
        success_plan.is_high_potential_account,
        success_plan.has_target_gld_delta,
        success_plan.is_rapid_implementation,

        -- Timestamps
        success_plan.actual_start_date,
        success_plan.created_date,
        success_plan.active_date,
        success_plan.cancelled_date,
        success_plan.closed_date,
        success_plan.target_first_payment_date,
        success_plan.of_expected_go_live_date,
        success_plan.current_expected_go_live_date,
        success_plan.target_go_live_date,
        success_plan.latest_commitment_month,

        -- Timestamps
        success_plan.created_at,
        success_plan.updated_at,
        success_plan._fivetran_synced,
        success_plan.onboarding_assignment_timestamp

    from
        success_plan as success_plan
        left join existing_products as products
            on success_plan.success_plan_id = products.success_plan_id
)

select *
from final
