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
    select
        organization_id,
        min(actual_go_live_date_corrected) as actual_go_live_date_corrected

    from {{ ref('cs_onboarding') }}

    group by all
),

onboarding_dates as ( -- First onboarding_completion_date record per org
    select
        organization_id_2_gc as organization_id,
        min(onboarding_completed_at_gc) as onboarding_completed_at_gc

    from {{ ref('stg_gainsight_deel__company_history') }}

    where
        onboarding_completed_at_gc is not null

    group by all
),

daily_engagement_with_onboarding as (
    select
        de.*,
        coalesce(cso.actual_go_live_date_corrected, od.onboarding_completed_at_gc) as onboarding_completion_date

    from
        daily_engagement as de
        left join cs_onboarding as cso
            on
                de.organization_id = cso.organization_id
                -- need to ensure that cso.organization_id is not null (if the organization actually exists in cso) even if cso.actual_go_live_date_corrected is null
                and de.reporting_date >= coalesce(cso.actual_go_live_date_corrected, '1900-01-01')
        left join onboarding_dates as od
            on
                de.organization_id = od.organization_id
                -- this join should only happen for self-onboarding companies (that don't exist in cs_onboarding)
                and cso.organization_id is null
                and de.reporting_date >= od.onboarding_completed_at_gc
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
        account_csm_id as account_csm_id_end_last_quarter,
        reporting_date as date_end_last_quarter,
        date_trunc('quarter', reporting_date + interval '1 day') as reporting_quarter, -- Adds a day to report on the following quarter
        is_onboarding_complete as was_onboarding_complete_end_last_quarter,
        is_escalations_only as was_escalations_only_end_last_quarter,
        is_csm_scaled_pooled as was_csm_scaled_pooled_end_last_quarter,
        account_csm_name as account_csm_name_end_last_quarter,
        csm_engagement_framework_status as csm_engagement_framework_status_end_last_quarter,
        csm_engagement_framework_score as target_baseline_csm_engagement_framework_score,
        csm_client_segment_at_date as csm_client_segment_end_last_quarter

    from
        daily_engagement_with_framework

    where
        reporting_date = last_day(reporting_date, 'QUARTER') -- Reports last day of the quarter
        and is_active_in_month
),

job_titles as (
    select
        hp.work_email,
        iet.employment_term_effective_date::date as title_valid_from,
        coalesce(dateadd(day, -1, lead(title_valid_from) over (partition by hp.work_email order by title_valid_from asc)), current_date)
            as title_valid_until_or_today,
        iet.job_title,
        case
            when lower(iet.job_title) like '%head%' then 'head_of_cs'
            when lower(iet.job_title) like '%associate%director%' then 'associate_cs_director'
            when lower(iet.job_title) like '%director%' then 'cs_director'
            when lower(iet.job_title) like '%lead%' then 'cs_lead'
            when lower(iet.job_title) like '%advocate%' then 'cs_advocate'
            when lower(iet.job_title) like '%consultant%' then 'cs_consultant'
            when lower(iet.job_title) like 'senior manager,%' then 'senior_cs_manager'
            when lower(iet.job_title) like 'manager,%' then 'cs_manager'
            when lower(iet.job_title) like '%senior%customer%success%manager%' then 'senior_csm'
            when
                (lower(iet.job_title) like '%associate%customer%success%manager%' or lower(iet.job_title) like '%customer%success%associate%')
                then 'associate_csm'
            when lower(iet.job_title) like '%customer%success%manager%' then 'csm'
            else 'other'
        end as job_title_adjusted,
        iff(job_title_adjusted in ('senior_csm', 'csm', 'associate_csm'), job_title_adjusted, 'senior_csm') as engagement_score_target_level

    from
        {{ ref('int_employment_terms') }} as iet
        inner join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on iet.hris_profile_id = hp.hris_profile_id

    where
        iet.organization_id = '3536'
        and lower(iet.job_title) like '%customer%success%'
        and hp.work_email is not null
),

final as (
    select
        -- IDs
        de.unique_key,
        de.organization_id,
        de.account_csm_id,
        tb.account_csm_id_end_last_quarter,

        -- Strings
        de.csm_client_segment_at_date,
        de.client_engagement_status,
        de.account_csm_email,
        de.saas_primary_product_codes_m0,
        de.csm_engagement_framework_status,
        tb.csm_engagement_framework_status_end_last_quarter,
        tb.csm_client_segment_end_last_quarter,
        -- If the CSM ID is null or corresponds to 'Scaled Pooled' or 'CSM Team', we cannot assign a job title and the score target level must be specific to such groups
        iff(
            coalesce(de.account_csm_name, 'other') in ('csm urgent assist', 'csm team', 'support team', 'other'),
            '',
            coalesce(jt.job_title, jt_fallback.job_title)
        ) as account_csm_job_title_end_last_quarter,
        iff(
            coalesce(de.account_csm_name, 'other') in ('csm urgent assist'),
            '',
            coalesce(jt.job_title_adjusted, jt_fallback.job_title_adjusted)
        ) as account_csm_job_title_adjusted_end_last_quarter,
        iff(
            coalesce(de.account_csm_name, 'other') in ('csm team', 'support team', 'other'),
            'no_target',
            iff(
                coalesce(de.account_csm_name, 'other') in ('csm urgent assist'),
                'scaled_pooled',
                coalesce(jt.engagement_score_target_level, jt_fallback.engagement_score_target_level)
            )
        ) as engagement_score_target_level,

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
        de.reporting_date = date_trunc('quarter', de.reporting_date) as is_first_date_reporting_quarter,
        de.is_almost_disengaged,
        de.is_disengaged,
        de.is_low_engagement,
        de.is_high_engagement,
        de.is_golden_organization,
        de.is_onboarding_complete,
        tb.organization_id is not null and tb.was_onboarding_complete_end_last_quarter as was_onboarding_complete_end_last_quarter,
        de.has_slack_channel,
        de.is_escalations_only,
        de.is_csm_scaled_pooled,
        tb.organization_id is not null and tb.was_csm_scaled_pooled_end_last_quarter as was_csm_scaled_pooled_end_last_quarter,
        de.has_new_saas_primary_product_added,
        de.has_saas_expansion,
        de.has_order_form,
        de.is_active_in_month,
        tb.organization_id is not null as was_active_end_last_quarter,
        (
            de.is_active_in_month
            and (
                -- Prior to this date, clients assigned to the Scaled Pooled had to be excluded from the portfolio
                de.reporting_date >= '2025-01-01'
                or coalesce(lower(de.csm_client_segment_at_date), '') not like '%scale%'
            )
            and de.is_onboarding_complete
            and (
                de.account_csm_name = 'csm urgent assist'
                or not de.is_escalations_only
            )
        ) as is_included_in_portfolio,
        (
            tb.organization_id is not null
            and (
                -- Prior to this date, clients assigned to the Scaled Pooled had to be excluded from the portfolio
                tb.date_end_last_quarter >= '2024-12-31'
                or coalesce(lower(tb.csm_client_segment_end_last_quarter), '') not like '%scale%'
            )
            and tb.was_onboarding_complete_end_last_quarter
            and (
                tb.account_csm_name_end_last_quarter = 'csm urgent assist'
                or not tb.was_escalations_only_end_last_quarter
            )
        ) as was_included_in_portfolio_end_last_quarter,
        (
            coalesce(de.account_csm_name, 'other') <> coalesce(tb.account_csm_name_end_last_quarter, 'other')
            and de.account_csm_name is not null
            and tb.account_csm_name_end_last_quarter is null
        ) as is_csm_first_assigned_in_quarter,
        (
            coalesce(de.account_csm_name, 'other') <> coalesce(tb.account_csm_name_end_last_quarter, 'other')
            and de.account_csm_name is not null
            and tb.account_csm_name_end_last_quarter is not null
        ) as is_csm_reassigned_in_quarter,
        (
            coalesce(de.account_csm_name, 'other') not in ('csm urgent assist', 'csm team', 'support team', 'other')
            and jt.work_email is null
        ) as is_csm_new_joiner_in_quarter,

        -- Dates
        de.reporting_date,
        date_trunc('quarter', de.reporting_date) as first_date_reporting_quarter,
        tb.date_end_last_quarter,
        de.onboarding_completion_date,
        de.last_activity_date,
        de.last_non_email_activity_date,
        de.latest_order_form_end_date

        -- Timestamps
        -- Semi-structured data
    from
        daily_engagement_with_framework as de
        left join quarterly_target_baseline as tb
            on
                de.organization_id = tb.organization_id
                and date_trunc('quarter', de.reporting_date) = tb.reporting_quarter
        left join job_titles as jt
            on
                dateadd(day, -1, date_trunc('quarter', de.reporting_date)) between jt.title_valid_from and jt.title_valid_until_or_today
                and de.account_csm_email = jt.work_email
        left join job_titles as jt_fallback
            on
                de.reporting_date between jt_fallback.title_valid_from and jt_fallback.title_valid_until_or_today
                and de.account_csm_email = jt_fallback.work_email

    where
        is_included_in_portfolio
        or (
            -- we need to include active / fully onboarded clients EOLQ to properly calculate target for 'Scaled Pooled'
            was_included_in_portfolio_end_last_quarter
            and was_csm_scaled_pooled_end_last_quarter
        )
)

select * from final
