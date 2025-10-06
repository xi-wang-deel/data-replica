-- fact_payroll_components.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly'],
) }}

with payroll_components as (
    select *
    from {{ ref('stg_deel_payroll_inputs_core__payroll_components') }}
),

recent_g2n_reports as (
    select
        client_legal_entity_id,
        max(work_cycle_start)::date as work_cycle_start
    from {{ ref('int_g2n_reports') }}
    -- getting only the reports with processed contracts. Objective is to get the "active cycles"
    where g2n_total_employees > 0
    group by 1
),

entity_first_parallel_cycle as (
    select
        payroll_legal_entity_id,
        min(cycle_start_date)::date as first_parallel_cycle_start_date
    from {{ ref('int_payroll_calendar_steps_mapped') }}
    where is_first_parallel_cycle
    group by 1
),

entity_first_regular_cycle as (
    select
        payroll_legal_entity_id,
        min(cycle_start_date)::date as first_regular_cycle_start_date
    from {{ ref('int_payroll_calendar_steps_mapped') }}
    where is_first_regular_cycle
    group by 1
),

entities__last_regular_cycles as (
    select
        payroll_legal_entity_id,
        max(cycle_start_date) as last_regular_cycle_start_date
    from {{ ref('fact_payroll_cycles') }}
    where
        payroll_event_type = 'REGULAR'
    group by 1
),

entities__last_payroll_report_submission as (
    select
        payroll_legal_entity_id,
        max(last_payroll_submitted_at) as last_payroll_report_submitted_at
    from {{ ref('fact_payroll_cycles') }}
    group by 1
),

first_payroll_component as (
    select
        legal_entity_id,
        min(created_at) as first_payroll_component_created_at
    from payroll_components
    group by 1
),

categories_enriched as (
    select
        sub.payroll_component_sub_category_id,
        sub.sub_category_label,
        cat.payroll_component_category_id,
        cat.category_label,
        cat.category_type,
        array_agg(catu.allowed_unit_of_measure) within group (order by catu.allowed_unit_of_measure asc) as list_allowed_unit_of_measure
    from {{ ref('stg_deel_payroll_inputs_core__payroll_component_sub_categories') }} as sub
        left join {{ ref('stg_deel_payroll_inputs_core__payroll_component_categories') }} as cat
            on sub.payroll_component_category_id = cat.payroll_component_category_id
        left join {{ ref('stg_deel_payroll_inputs_core__payroll_component_category_units') }} as catu
            on sub.payroll_component_sub_category_id = catu.payroll_component_sub_category_id
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['le.legal_entity_id', 'pc.payroll_component_id']) }} as unique_key,
        pc.payroll_component_id,
        le.legal_entity_id as payroll_legal_entity_id,
        lems.entity_mapping_status_id,
        ce.payroll_component_category_id,
        ce.payroll_component_sub_category_id,

        -- Strings
        le.legal_entity_name,
        le.country_code,
        case
            when lems.is_legal_entity_mapped = true then 'completed'
            when pc.payroll_component_id is not null then 'in_progress'
            when pc.payroll_component_id is null then 'not_started'
        end as entity_mapping_status,
        pc.title as payroll_component_title,
        pc.payroll_treatment_description,
        pc.payroll_component_type,
        ce.category_label,
        ce.category_type,
        ce.sub_category_label,
        pc.unit_of_measure,
        ce.list_allowed_unit_of_measure,

        -- Booleans
        coalesce(lems.is_legal_entity_mapped, false) as is_legal_entity_mapped, -- not all entities have a record in datasource
        coalesce(g2n.work_cycle_start >= current_date - interval '3 month', false) as has_g2n_report_last_three_months,
        coalesce(g2n.work_cycle_start >= current_date - interval '6 month', false) as has_g2n_report_last_six_months,

        /*
            assumption: Payroll component is mapped during onboarding if the payroll components is created/configured
             before cycle start date of the parallel run. If the entity don't have parallel cycle, should consider the first regular cycle.
            Aligned with stakeholders
        */

        iff(
            coalesce(first_comp.first_payroll_component_created_at::date, '2999-01-01')
            < coalesce(fpc.first_parallel_cycle_start_date, frc.first_regular_cycle_start_date, '2999-01-01')
            and is_legal_entity_mapped = true, true, false)
            as is_component_mapped_in_onboarding,

        -- Dates
        lrc.last_regular_cycle_start_date,

        -- Timestamps
        first_comp.first_payroll_component_created_at,
        iff(lems.is_legal_entity_mapped, lems.created_at, null) as entity_mapped_at, --don't have the actual mapping timestamp but created at is a good proxy after discussing with eng team
        pc.created_at as payroll_component_created_at,
        lprs.last_payroll_report_submitted_at

    from {{ ref('dim_legal_entity') }} as le
        left join payroll_components as pc
            on le.legal_entity_id = pc.legal_entity_id
        left join {{ ref('stg_deel_payroll_inputs_core__legal_entity_mapping_statuses') }} as lems
            on le.legal_entity_id = lems.legal_entity_id
        left join recent_g2n_reports as g2n
            on le.legal_entity_id = g2n.client_legal_entity_id
        left join entity_first_parallel_cycle as fpc
            on le.legal_entity_id = fpc.payroll_legal_entity_id
        left join entity_first_regular_cycle as frc
            on le.legal_entity_id = frc.payroll_legal_entity_id
        left join first_payroll_component as first_comp
            on le.legal_entity_id = first_comp.legal_entity_id
        left join categories_enriched as ce
            on pc.payroll_component_sub_category_id = ce.payroll_component_sub_category_id
        left join entities__last_regular_cycles as lrc
            on le.legal_entity_id = lrc.payroll_legal_entity_id
        left join entities__last_payroll_report_submission as lprs
            on le.legal_entity_id = lprs.payroll_legal_entity_id
)

select *
from final
