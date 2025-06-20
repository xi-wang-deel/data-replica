-- fact_compensation_cycles

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    unique_key = 'cycle_id',
    tags = ['daily']
  )
}}

with compensation_planning as (

    select * from {{ ref('int_deel_compensation_planning') }}
),

first_cycles as (

    select
        organization_id,
        min(comp_cycle_start_date) as first_cycle_start_date
    from compensation_planning
    group by organization_id

),

final as (

    select 
        cp.comp_cycle_id as cycle_id,
        cp.comp_cycle_name as cycle_name,
        cp.organization_id,
        cp.allow_salary_merit,
        cp.allow_salary_market,
        cp.allow_managers_to_edit_performance_scores,
        cp.is_published,
        iff(cp.comp_cycle_start_date = first_cycles.first_cycle_start_date, true, false) as is_org_first_cycle,
        cp.comp_cycle_start_date as cycle_start_date,
        cp.comp_cycle_end_date as cycle_end_date,
        cp.comp_cycle_ended_at as cycle_ended_at,
        cp.comp_cycle_created_at as cycle_created_at

    from compensation_planning as cp
        left join first_cycles on cp.organization_id = first_cycles.organization_id

)

select * from final
