-- cs_engagement.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with

daily_engagement as (
    select *
    from {{ ref('int_organization_engagement_daily') }}
),

cs_onboarding as (
    select distinct
        organization_id,
        actual_go_live_date_corrected as onboarding_completion_date

    from {{ ref('cs_onboarding') }}

    group by all
),

onboarding_dates as ( -- First onboarding_completion_date record per org
    select
        organization_id_2_gc,
        min(onboarding_completed_at_gc) as onboarding_completed_at_gc
    from {{ ref('stg_gainsight_deel__company_history') }}
    where onboarding_completed_at_gc is not null
    group by organization_id_2_gc
),

daily_engagement_with_onboarding as (
    select
        de.*,
        min(coalesce(cso.onboarding_completion_date, od.onboarding_completed_at_gc)) as onboarding_completion_date

    from
        daily_engagement as de
        left join cs_onboarding as cso
            on
                de.organization_id = cso.organization_id
                and de.reporting_date >= cso.onboarding_completion_date
        left join onboarding_dates as od
            on
                de.organization_id = od.organization_id_2_gc
                and cso.organization_id is null -- this join should only happen for self-onboarding companies (that don't exist in cs_onboarding)
                and de.reporting_date >= od.onboarding_completed_at_gc

    group by all
),

daily_engagement_with_framework as (
    select
        *,
        coalesce(onboarding_completion_date is not null, false) as is_onboarding_complete,

        case -- This field will be used by Luke to track CSM engament performance
            when not is_active_in_month
                then '0. Inactive'
            when has_order_form
                then '5. Has Order Form'
            when client_engagement_status = 'golden_expanding'
                then '4. Golden / Expanding'
            when client_engagement_status in ('golden_growing', 'golden_flat')
                then '3. Golden / Not Expanding'
            when client_engagement_status in ('high_engagement', 'low_engagement')
                then '2. Engaged / Not Golden'
            when client_engagement_status = 'disengaged'
                then '1. Disengaged'
        end as csm_engagement_framework_status,

        case -- This field will be used by Luke to track CSM engament performance
            when not is_active_in_month then 0
            when has_order_form then 4
            when client_engagement_status = 'golden_expanding' then 3
            when client_engagement_status in ('golden_growing', 'golden_flat') then 2
            when client_engagement_status in ('high_engagement', 'low_engagement') then 1
            when client_engagement_status = 'disengaged' then 0
        end as csm_engagement_framework_score
    from daily_engagement_with_onboarding
),

quarterly_target_baseline as (
    select
        organization_id,
        reporting_date,
        date_trunc('quarter', reporting_date + interval '1 day') as reporting_quarter, -- Adds a day to report on the following quarter
        is_onboarding_complete,
        csm_engagement_framework_status as csm_engagement_framework_status_end_last_quarter,
        csm_engagement_framework_score as target_baseline_csm_engagement_framework_score,
        csm_client_segment_at_date as csm_client_segment_end_last_quarter
    from daily_engagement_with_framework
    where
        reporting_date = last_day(reporting_date, 'QUARTER') -- Reports last day of the quarter
        and is_active_in_month
),

final as (
    select
        -- IDs
        de.unique_key,
        de.organization_id,
        de.account_csm_id,

        -- Strings
        de.csm_client_segment_at_date,
        de.client_engagement_status,
        de.saas_primary_product_codes_m0,
        de.csm_engagement_framework_status,
        tb.csm_engagement_framework_status_end_last_quarter,
        tb.csm_client_segment_end_last_quarter,

        case
            when de.has_slack_channel then 'Slack Engagement'
            when de.is_high_engagement then 'High Engagement'
            when de.is_low_engagement then 'Low Engagement'
            when de.is_disengaged then 'Disengaged'
        end as engagement_strength,

        -- Numerics
        de.engagement_window_length,
        de.days_since_last_activity,
        de.days_since_last_non_email_activity,
        de.csm_engagement_framework_score,
        coalesce(tb.target_baseline_csm_engagement_framework_score, 0) as target_baseline_csm_engagement_framework_score,
        de.total_golden_points,
        de.total_points_to_golden,
        de.saas_revenue_growth_in_window,
        de.num_saas_primary_products_added,

        -- Booleans
        -- The model filters for all dates before today so we need the flag yesterday as "now"
        (de.is_week_last_day_or_now or de.reporting_date = current_date - interval '1 day') as is_week_last_day_or_now,
        (de.is_month_last_day_or_now or de.reporting_date = current_date - interval '1 day') as is_month_last_day_or_now,
        (de.is_quarter_last_day_or_now or de.reporting_date = current_date - interval '1 day') as is_quarter_last_day_or_now,
        (de.is_year_last_day_or_now or de.reporting_date = current_date - interval '1 day') as is_year_last_day_or_now,
        de.is_almost_disengaged,
        de.is_disengaged,
        de.is_low_engagement,
        de.is_high_engagement,
        de.is_golden_organization,
        de.is_onboarding_complete,
        tb.organization_id is not null and tb.is_onboarding_complete as was_onboarding_complete_end_last_quarter,
        de.has_slack_channel,
        de.has_new_saas_primary_product_added,
        de.has_saas_expansion,
        de.has_order_form,
        de.is_active_in_month,
        tb.organization_id is not null as was_active_end_last_quarter,
        (
            de.is_active_in_month
            and coalesce(lower(de.csm_client_segment_at_date), '') not like '%scale%'
            and de.is_onboarding_complete
        ) as is_included_in_portfolio,
        (
            tb.organization_id is not null
            and coalesce(lower(tb.csm_client_segment_end_last_quarter), '') not like '%scale%'
            and tb.is_onboarding_complete
        ) as was_included_in_portfolio_end_last_quarter,

        -- Dates
        de.reporting_date,
        de.onboarding_completion_date,
        de.last_activity_date,
        de.last_non_email_activity_date,
        de.latest_order_form_end_date

        -- Timestamps
        -- Semi-structured data
    from daily_engagement_with_framework as de
        left join quarterly_target_baseline as tb
            on
                de.organization_id = tb.organization_id
                and date_trunc('quarter', de.reporting_date) = tb.reporting_quarter
    where
        de.is_active_in_month
        or was_active_end_last_quarter -- we need to include clients active EOQ to properly calculate target
)

select * from final
