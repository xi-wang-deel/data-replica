-- int_gainsight_success_plan_by_product.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['gainsight']
  )
}}

with 

success_plan as (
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

sp_product as (
    select
        sp.*,
        -- For success plans that have values in the product-specific measures, the relevant information can be extracted
        -- from the product-specific fields, such as sales_price_cpq_peo.
        -- For the remaining success plans, the product can be enhanced based on the success plan type,
        -- which enables the identification of products such as GP, HRIS, and USP.
        case
            when coalesce(p.product, lower(sp.success_plan_type)) = 'embedded payroll'
                then 'usp'
            when coalesce(p.product, lower(sp.success_plan_type)) = 'shield'
                then 'cor'
            else coalesce(p.product, lower(sp.success_plan_type))
        end as primary_product_code,
        p.sales_expected_total_quantity,
        p.sales_expected_first_pay_cycle_quantity,
        p.obm_expected_first_pay_cycle_quantity,
        p.sales_price_cpq,
        p.obm_expected_first_pay_cycle_quantity * p.sales_price_cpq as obm_expected_first_pay_cycle_mrr,

    from
        success_plan as sp
        left join existing_products as p
            on sp.success_plan_id = p.success_plan_id
),

first_status_movement as (
    select
        success_plan_id,
        min(partition_date) as first_status_movement_date

    from {{ ref('int_gainsight_success_plan_history') }}

    where success_plan_status in ('Planned', 'Planned OLD', 'In Progress')

    group by all
),

spp_enhanced as (
    select
        spp.*,
        date_trunc(month, spp.actual_start_date) as actual_start_month,
        date_trunc(month, spp.closed_date) as closed_month,

        fsm.first_status_movement_date,
        datediff(day, spp.created_date, fsm.first_status_movement_date) as days_obm_assigned_to_first_status_movement,

    from
        sp_product as spp
        left join first_status_movement as fsm
            on spp.success_plan_id = fsm.success_plan_id
),

int_legal_entity as (
    select
        legal_entity_id,
        first_peo_regular_cycle_start_date::date as first_peo_regular_cycle_start_date

    from {{ ref('int_legal_entity') }}
),

first_regular_approved_cycle_start_dates as (
    select
        ipe.payroll_legal_entity_id,
        min(ipe.cycle_start_date::date) as first_regular_approved_cycle_start_date

    from 
        {{ ref('int_payroll_events') }} as ipe
        inner join {{ ref('int_payroll_calendar_steps_mapped') }} as ipcsm
            on ipe.payroll_event_id = ipcsm.payroll_event_id

    where
        ipcsm.first_payroll_approved_at is not null
        and ipe.payroll_event_type = 'REGULAR'

    group by 1
),

sppe_enriched_by_entity as (
    select
        sppe.*,
        case
            when lower(sppe.success_plan_type) in ('gp', 'embedded payroll', 'managed usp') 
                then fracsd.first_regular_approved_cycle_start_date
            when lower(sppe.success_plan_type) = 'peo' 
                then ile.first_peo_regular_cycle_start_date
            else null
        end as payroll_kickoff_date,

    from
        spp_enhanced as sppe
        left join int_legal_entity as ile
            on sppe.entity_id = ile.legal_entity_id
        left join first_regular_approved_cycle_start_dates as fracsd
            on sppe.entity_id = fracsd.payroll_legal_entity_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['success_plan_id', 'primary_product_code']) }} as unique_key,
        success_plan_id,
        gs_creator_id,
        sf_owner_id,
        gs_owner_id,
        pim_id,
        gs_manager_id,
        success_plan_type_id,
        gs_company_id,
        organization_id,
        sf_account_id,
        entity_id,
        relationship_id,
        status_id,
        sf_opportunity_id,
        cor_opportunity_line_item_id,
        eor_opportunity_line_item_id,
        gp_opportunity_line_item_id,
        ic_opportunity_line_item_id,
        peo_opportunity_line_item_id,
        usp_opportunity_line_item_id,
        onboarding_project_id,

        -- Strings
        success_plan_name,
        success_plan_country,
        country_code,
        success_plan_location,
        location_code,
        success_plan_type,
        success_plan_status,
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
        pim_email,
        pim_name,
        pim_manager_email,
        pim_manager_name,
        primary_product_code,
        pim_implementation_type,
        onboarding_project_name,
        kickoff_status,
        payroll_activation_status,
        payroll_discovery_call_status,
        onboarding_status,
        document_submission_status,
        deposit_payment_status,
        pay_pro_setup,
        review_benefits_requirements,
        future_benefits_deduction_alignment,
        benefits_deduction_setup_status,
        ytdparallel_data_review_status,
        state_and_local_registration_status,
        deel_training_status,
        pim_first_payroll_status,
        onboarding_internal_handover_status,
        employees_onboarding_status,
        monday_com_board,
        
        -- Numbers
        sales_expected_total_quantity,
        sales_expected_first_pay_cycle_quantity,
        obm_expected_first_pay_cycle_quantity,
        sales_price_cpq,
        initial_mrr_sales,
        obm_expected_first_pay_cycle_mrr,
        onboarding_complexity_score,
        hours_system_sync,
        days_obm_assigned_to_in_progress,
        target_gld_delta,
        days_onboarding_closure,
        objective_closed_won,
        objective_open,
        objective_closed_lost,
        objective_total,
        task_open,
        task_closed,
        complexity_index,
        count_parallel_runs,
        days_obm_assigned_to_first_status_movement,

        -- Booleans
        is_created,
        is_open,
        is_cancelled,
        is_closed,
        is_high_potential_account,
        has_target_gld_delta,
        is_rapid_implementation,

        -- Dates
        actual_start_date,
        created_date,
        active_date,
        cancelled_date,
        closed_date,
        target_first_payment_date,
        of_expected_go_live_date,
        current_expected_go_live_date,
        target_go_live_date,
        latest_commitment_month,
        actual_start_month,
        closed_month,
        first_status_movement_date,
        payroll_kickoff_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,
        onboarding_assignment_timestamp

    from sppe_enriched_by_entity
)

select *

from final
