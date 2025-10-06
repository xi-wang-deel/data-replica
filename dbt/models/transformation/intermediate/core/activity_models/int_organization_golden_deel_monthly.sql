-- int_organization_golden_deel_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with int_golden_deel_history as (
    select *
    from {{ ref('int_golden_deel_history_deduped') }}
--     where -- below filters are defined by the Golden Deel Analytics Group
--         total_active_contracts > 0
--         and csm_journey = 'CSM Owned'
--         and coalesce(is_organization_churned, false) = false
),

int_golden_deel_history_agg as (
    /* Note that this modeling is not specific to a business unit, we report golden deel on the organization level */
    select
        date_trunc(month, observed_date::date) as reporting_month,
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id,
        avg(total_points)::int as golden_deel_points,
        avg(golden_threshold)::int as golden_threshold,
        max(is_golden_organization) as is_organization_golden
    from int_golden_deel_history
    where
        observed_date::date = last_day(observed_date::date)
        or observed_date::date = current_date() - interval '1 day'
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }}
            as unique_key,
        reporting_month,
        organization_id,
        golden_deel_points,
        golden_threshold,
        is_organization_golden
    from int_golden_deel_history_agg
)

select *
from final
