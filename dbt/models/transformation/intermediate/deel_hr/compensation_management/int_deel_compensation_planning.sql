-- int_deel_compensation_planning

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with organizations as (
    select *
    from {{ ref('stg_compensation_management_public_stream__organizations') }}
),

comp_cycles as (
    select *
    from {{ ref('stg_compensation_management_public_stream__comp_cycles') }}
),

joined as (
    select
        comp_cycles.id as comp_cycle_id,
        comp_cycles.name as comp_cycle_name,
        organizations.deel_organization_id as organization_id,
        comp_cycles.allow_salary_merit,
        comp_cycles.allow_salary_market,
        comp_cycles.is_published,
        comp_cycles.allow_managers_to_edit_performance_scores,
        comp_cycles.start_date as comp_cycle_start_date,
        comp_cycles.end_date as comp_cycle_end_date,
        comp_cycles.ended_at as comp_cycle_ended_at,
        comp_cycles.created_at as comp_cycle_created_at,
        comp_cycles.updated_at as comp_cycle_updated_at

    from comp_cycles

        inner join organizations on comp_cycles.organization_id = organizations.id

),

final as (

    select * from joined
)

select *
from final
