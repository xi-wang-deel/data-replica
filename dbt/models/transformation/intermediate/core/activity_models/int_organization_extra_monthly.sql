-- int_organization_extra_monthly

{{
  config(
    materialized = 'table',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}

-- Importing CTEs
with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as month
    from {{ ref('int_date') }}
    where date <= current_date()
),

eor_equity as ( -- import eor equity service org stats
    select
        organization_id::string as organization_id,
        date_trunc('month', enabled_as_direct_grant_date) as enabled_as_direct_grant_month,
        coalesce(date_trunc('month', disabled_as_direct_grant_date), current_date) as disabled_as_direct_grant_month,
        date_trunc('month', enabled_as_deel_grant_date) as enabled_as_deel_grant_month,
        coalesce(date_trunc('month', disabled_as_deel_grant_date), current_date) as disabled_as_deel_grant_month
    from {{ ref('stg_deel_public__equity_enabled_organizations') }}
),

equity_integration as ( -- import equity integration stats
    select
        activity_month,
        organization_id::string as organization_id
    from {{ ref('int_integration_activities_stitched') }}
    where
        integration_built_by = 'deel'
        and integration_category = 'equity'
        and deleted_month is null
),


active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id::text as organization_id,
        min(enabled_as_direct_grant_month)::date as start_date,
        max(disabled_as_direct_grant_month)::date as end_date
    from eor_equity
    group by all

    union all

    select
        organization_id::text as organization_id,
        min(enabled_as_deel_grant_month)::date as start_date,
        max(disabled_as_deel_grant_month)::date as end_date
    from eor_equity
    group by all

    union all

    select
        organization_id::text as organization_id,
        min(activity_month)::date as start_date,
        max(activity_month)::date as end_date
    from equity_integration
    group by all
),

combined_org_ranges as ( -- get start and end date per org per - used in date spine
    select
        organization_id,
        date_trunc(month, min(start_date))::date as start_date,
        date_trunc(month, max(end_date))::date as end_date
    from active_org_ranges
    group by all
),

active_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.month', 'cor.organization_id']) }} as unique_key,
        d.month as reporting_month,
        cor.organization_id
    from
        date_base as d
        inner join combined_org_ranges as cor
            on d.month between cor.start_date and cor.end_date
),

final as (
    select
        od.unique_key,
        od.reporting_month,
        od.organization_id,

        -- Equity integration
        iff(i.organization_id is not null, true, false) as has_equity_integration_active_monthly,

        -- Eor Equity service
        iff(eeo_direct_grant.organization_id is not null, true, false)
            as is_eor_equity_enabled_as_direct_grant_monthly,
        iff(eeo_deel_grant.organization_id is not null, true, false) as is_eor_equity_enabled_as_deel_grant_monthly,
        iff(eeo_deel_grant.organization_id is not null or eeo_direct_grant.organization_id is not null, true, false)
            as is_eor_equity_enabled_monthly

    from active_org_date_spine as od
        left join eor_equity as eeo_direct_grant
            on
                od.organization_id = eeo_direct_grant.organization_id
                and od.reporting_month between eeo_direct_grant.enabled_as_direct_grant_month and eeo_direct_grant.disabled_as_direct_grant_month
        left join eor_equity as eeo_deel_grant
            on
                od.organization_id = eeo_deel_grant.organization_id
                and od.reporting_month between eeo_deel_grant.enabled_as_deel_grant_month and eeo_deel_grant.disabled_as_deel_grant_month
        left join equity_integration as i
            on
                od.reporting_month = i.activity_month
                and od.organization_id = i.organization_id
)

select *
from final
