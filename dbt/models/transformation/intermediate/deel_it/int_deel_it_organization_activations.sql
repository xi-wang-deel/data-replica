-- int_deel_it_organization_activations

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with activity as (

    select distinct
        date_trunc('month', reporting_date) as date_month,
        organization_id,
        true as was_active
    from {{ ref('int_deel_it_bookings') }}
    where reporting_type in (
        'purchase',
        'rental',
        'service',
        'warranty',
        'saas',
        'mdm',
        'store_and_reuse_fee'
    )

),

months as (

    select distinct date_trunc('month', date_day) as date_month
    from {{ ref('int_deel_it_calender') }}
    where date_trunc('month', date_day) < date_trunc('month', current_date())

),

orgs as (

    select distinct organization_id
    from activity

),

month_org_spine as (

    select
        months.date_month,
        orgs.organization_id
    from months
        cross join orgs

),

org_active_months as (

    select
        month_org_spine.date_month,
        month_org_spine.organization_id,
        coalesce(activity.was_active, false) as was_active
    from month_org_spine
        left join activity
            on
                month_org_spine.date_month = activity.date_month
                and month_org_spine.organization_id = activity.organization_id

),

lagged_activity as (

    select
        org_active_months.date_month,
        org_active_months.organization_id,
        org_active_months.was_active,
        lag(org_active_months.was_active, 1) over (
            partition by org_active_months.organization_id
            order by org_active_months.date_month
        ) as was_active_prior_month
    from org_active_months

),

activations as (

    select
        lagged_activity.date_month,
        lagged_activity.organization_id,
        lagged_activity.was_active,
        lagged_activity.was_active_prior_month,
        coalesce(
            lagged_activity.was_active_prior_month
            and not lagged_activity.was_active,
            false
        ) as has_become_inactive,
        coalesce(
            not lagged_activity.was_active_prior_month
            and lagged_activity.was_active,
            false
        ) as has_become_active
    from lagged_activity

),

org_latest_activations as (

    select
        activations.organization_id,
        max(activations.date_month) as latest_date_month,
        max(case when activations.has_become_inactive then activations.date_month end) as latest_inactive_date,
        max(case when activations.has_become_active then activations.date_month end) as latest_activation_date
    from activations
    group by activations.organization_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['activations.date_month', 'activations.organization_id']) }} as unique_key,
        activations.date_month,
        activations.organization_id,
        activations.was_active,
        activations.was_active_prior_month,
        activations.has_become_inactive,
        activations.has_become_active,
        org_latest_activations.latest_inactive_date,
        org_latest_activations.latest_activation_date,
        case
            when org_latest_activations.latest_inactive_date is not null and org_latest_activations.latest_activation_date is null then true
            when org_latest_activations.latest_inactive_date is null and org_latest_activations.latest_activation_date is not null then false
            when org_latest_activations.latest_inactive_date is null and org_latest_activations.latest_activation_date is null then false
            when org_latest_activations.latest_inactive_date > org_latest_activations.latest_activation_date then true
        end as is_currently_inactive,
        org_latest_activations.latest_date_month = activations.date_month as is_latest_date_month
    from activations
        left join org_latest_activations
            on activations.organization_id = org_latest_activations.organization_id

)

select *
from final
