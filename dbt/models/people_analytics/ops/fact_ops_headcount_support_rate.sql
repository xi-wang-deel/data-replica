-- fact_ops_headcount_support_rate.sql

{{
  config(
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
  )
}}

{% set channel_categories = dbt_utils.get_column_values(
        table=ref('int_zendesk_support_deel__support_cases'),
        column='via_channel_category'
    )
%}

with internal_department_costs as (
    select
        *,
        case
            when base_month <= '2025-02-01' and department_tier_2 = 'Customer Support & Services'
                then 'Customer Support & Services' -- there was an org restructure in Feb 2025 that moved this department
            when base_month <= '2025-02-01' and department_tier_3 = 'Customer Support & Services'
                then null
            when department_tier_2 in ('Customer Success', 'Customer Onboarding')
                then department_tier_2 -- these departments include regions in the name, we want to remove this
            else nullif(department_tier_3, '')
        end as department, -- refactor department to take the org restructure into account
        sum(headcount) over (partition by department, simplified_job_title, base_month) as monthly_role_type_count,
        case
            -- this should obscure any role titles that have less than 3 people working in them by grouping together as "other".
            -- the reason for this is to protect the salary data
            when monthly_role_type_count < 3
                then 'Other'
            else simplified_job_title
        end as role_type
    from {{ ref('fact_internal_department_costs') }}
),

zendesk_support_cases as (
    select *
    from {{ ref('int_zendesk_support_deel__support_cases') }}
),

monthly_support_cases as (
    select
        date_trunc('month', solved_at) as closed_month,
        case_type,
        count(*) as support_cases,
        {% for channel in channel_categories %} --noqa
            count(case when via_channel_category = '{{ channel }}' then root_ticket_id end) as {{ channel }}_support_cases, --noqa
        {% endfor %} --noqa
    from
        zendesk_support_cases
    group by all
),

monthly_headcount as (
    select
        department,
        role_type,
        base_month,
        sum(headcount) as headcount,
        sum(starters) as new_starters,
        sum(terminated_workers) as terminated_workers,
        sum(worker_cost_usd) as worker_cost_usd
    from
        internal_department_costs
    where department_top_level = 'COGS'
    group by all
),

final as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['hc.base_month', 'hc.role_type', 'hc.department']) }} as unique_key,

        -- Strings
        hc.department,
        hc.role_type,

        -- Numerics
        hc.headcount,
        hc.new_starters,
        hc.terminated_workers,
        hc.worker_cost_usd,
        coalesce(sc.support_cases, 0) as support_cases,
        coalesce(sc.email_support_cases, 0) as email_support_cases,
        coalesce(sc.native_messaging_support_cases, 0) as native_messaging_support_cases,
        coalesce(sc.voice_support_cases, 0) as voice_support_cases,
        coalesce(sc.slack_support_cases, 0) as slack_support_cases,
        coalesce(sc.social_media_support_cases, 0) as social_media_support_cases,
        coalesce(sc.mobile_support_cases, 0) as mobile_support_cases,
        coalesce(sc.wechat_support_cases, 0) as wechat_support_cases,
        coalesce(sc.google_rcs_support_cases, 0) as google_rcs_support_cases,

        -- Dates
        hc.base_month as month

    from
        monthly_headcount as hc
        left join monthly_support_cases as sc
            on
                hc.base_month = sc.closed_month
                and hc.department = sc.case_type

    where
        hc.department is not null
)

select *
from final
