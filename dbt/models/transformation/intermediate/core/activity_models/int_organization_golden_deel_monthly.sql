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
    from {{ ref('int_golden_deel_history') }}
--     where -- below filters are defined by the Golden Deel Analytics Group
--         total_active_contracts > 0
--         and csm_journey = 'CSM Owned'
--         and coalesce(is_organization_churned, false) = false
),

int_golden_deel_history_agg as (
    /* Note that this modeling is not specific to a business unit, we report golden deel on the organization level */
    select
        date_trunc(month, observed_at::date) as reporting_month,
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id,
        coalesce(null, 'no_business_unit_attributed') as business_unit,
        coalesce(null, 'no_primary_product_attributed') as primary_product_code,
        avg(total_points)::int as golden_deel_points,
        max(is_golden_organization) as is_organization_golden
    from int_golden_deel_history
    where
        observed_at::date = last_day(observed_at::date)
        or observed_at::date = current_date() - interval '1 day'
    group by 1, 2, 3, 4
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        golden_deel_points,
        is_organization_golden
    from int_golden_deel_history_agg
)

select *
from final
