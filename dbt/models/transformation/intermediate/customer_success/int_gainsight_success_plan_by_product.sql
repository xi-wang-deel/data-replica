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

normal_sps as (
    select
        *,
        case
            when success_plan_type in ('ATS') then 'ats'
            when success_plan_type in ('Deel Engage') then 'eng'
            when success_plan_type in ('Deel IT / Hofy') then 'it'
            when success_plan_type in ('EOR') then 'eor'
            when success_plan_type in ('Embedded Payroll', 'Managed USP') then 'usp'
            when success_plan_type in ('GP') then 'gp'
            when success_plan_type in ('HRIS', 'Compensation', 'CS HRIS') then 'hris'
            when success_plan_type in ('IC') then 'ic'
            when success_plan_type in ('PEO') then 'peo'
            when success_plan_type in ('COR') then 'cor'
            when success_plan_type in ('WFP') then 'wfp'
            else 'no_primary_product_attributed'
        end as primary_product_code,
        obm_expected_first_pay_cycle_quantity * price as obm_expected_first_pay_cycle_mrr
    
    from success_plan

    where success_plan_type not in ('Core', 'Onboarding Core Low')
),

core_sps_stg1 as (
    {% set product = ["eor", "ic", "cor"] %}
    {% for field in product %}

        select
            success_plan_id,
            '{{ field }}' as primary_product_code,
            sales_expected_first_pay_cycle_quantity_{{ field }} as sales_expected_first_pay_cycle_quantity,
            sales_expected_total_quantity_{{ field }} as sales_expected_total_quantity,
            obm_expected_first_pay_cycle_quantity_{{ field }} as obm_expected_first_pay_cycle_quantity,
            sales_price_cpq_{{ field }} as price

        from success_plan

        where success_plan_type in ('Core', 'Onboarding Core Low')

        {% if not loop.last -%} union all {%- endif %}
    {% endfor %}
),

core_sps_stg2 as (
    select *

    from core_sps_stg1

    where coalesce(sales_expected_first_pay_cycle_quantity, obm_expected_first_pay_cycle_quantity, price) is not null
),

core_sps_stg3 as (
    select
        sp.*,
        coalesce(css.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        css.obm_expected_first_pay_cycle_quantity * css.price as obm_expected_first_pay_cycle_mrr

    from
        success_plan as sp
        left join core_sps_stg2 as css
            on sp.success_plan_id = css.success_plan_id

    where sp.success_plan_type in ('Core', 'Onboarding Core Low')
),

sps_union as (
    select *

    from normal_sps

    union all
    
    select *

    from core_sps_stg3
),

first_status_movement as (
    select
        success_plan_id,
        min(partition_date) as first_status_movement_date

    from {{ ref('int_gainsight_success_plan_history') }}

    where success_plan_status in ('Planned', 'Planned OLD', 'In Progress')

    group by all
),

sps_enhanced as (
    select
        su.*,
        fsm.first_status_movement_date,
        datediff(day, su.created_date, fsm.first_status_movement_date) as days_obm_assigned_to_first_status_movement

    from
        sps_union as su
        left join first_status_movement as fsm
            on su.success_plan_id = fsm.success_plan_id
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

sps_enriched_by_entity as (
    select
        se.*,
        case
            when lower(se.success_plan_type) in ('gp', 'embedded payroll', 'managed usp') 
                then fracsd.first_regular_approved_cycle_start_date
            when lower(se.success_plan_type) = 'peo' 
                then ile.first_peo_regular_cycle_start_date
            else null
        end as payroll_kickoff_date

    from
        sps_enhanced as se
        left join int_legal_entity as ile
            on se.entity_id = ile.legal_entity_id
        left join first_regular_approved_cycle_start_dates as fracsd
            on se.entity_id = fracsd.payroll_legal_entity_id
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
        sf_opportunity_line_item_id,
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
        pim_implementation_type,
        primary_product_code,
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
        deel_entity_type,
        opportunity_owner_segment,
        
        -- Numbers
        initial_mrr_sales,
        obm_expected_first_pay_cycle_mrr,
        onboarding_complexity_score,
        hours_system_sync,
        days_obm_assigned_to_in_progress,
        target_gld_delta,
        days_onboarding_closure,
        days_created_to_target_gld,
        days_active_to_target_gld,
        objective_closed_won,
        objective_open,
        objective_closed_lost,
        objective_total,
        task_open,
        task_closed,
        complexity_index,
        count_parallel_runs,
        sales_expected_first_pay_cycle_quantity,
        sales_expected_total_quantity,
        obm_expected_first_pay_cycle_quantity,
        price,
        days_obm_assigned_to_first_status_movement,

        -- Booleans
        is_created,
        is_open,
        is_cancelled,
        is_closed,
        is_high_potential_account,
        has_target_gld_delta,
        is_rapid_implementation,

        -- Timestamps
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
        first_status_movement_date,
        payroll_kickoff_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,
        onboarding_assignment_timestamp

    from sps_enriched_by_entity
)

select *

from final
