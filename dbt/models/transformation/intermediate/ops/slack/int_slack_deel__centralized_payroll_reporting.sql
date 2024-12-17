-- int_slack_deel__centralized_payroll_reporting.sql

{{
  config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
  )
}}

with submissions as (
    select
        r.* exclude assigned_prms_slack_id,
        f.value as assigned_prms_slack_id
    from {{ ref('stg_google_sheets_deel__centralized_payroll_reporting_ops_control') }} as r,
        table(flatten(input => split(r.assigned_prms_slack_id, ','))) as f
),

slack_users as (
    select
        slack_user_id,
        profile_email
    from {{ ref('stg_slack_deel__users') }}
),

country_assignments as (
    select
        assignment_id,
        admin_profile_id,
        assigned_role,
        assigned_email,
        country_code
    from {{ ref('int_country_assignments_activity') }} -- to be replaced with snapshot and join by date as well
    where
        assigned_role in ('Payroll Regional Lead', 'Payroll Team Lead')
        and is_current_state = true
),

roles as (
    select
        assignment_id,
        country_code
    from {{ ref('int_country_role_requirements') }} -- to be replaced with snapshot and join by date as well
    where assignment_id in ('63', '64')
),

country as (
    select
        alpha_2,
        common_name,
        webflow_name
    from {{ ref('int_country') }}
),

-- prms_capacity as (
--     select
--         admin_profile_id,
--         assigned_email,
--         country_code
--         --count(distinct country_code) as country_assigned,
--         --1.0 / count(distinct country_code) as prm_capacity_per_country
--     from country_assignments
--     where assigned_role = 'PRM'
--     --group by 1, 2
-- ),

final as (
    select

        -- IDs
        s.submission_id,

        -- Strings
        s.country_name,
        c.alpha_2 as country_code,
        s.weekly_highlights,
        s.weekly_lowlights,
        s.brief_summary_of_the_risk_root_cause,


        -- Numerics
        s.zd_total_tickets_resolved,
        s.zd_frt_pct,
        s.zd_nrt_pct,
        s.zd_tpt_solved_within_24hs_pct,
        s.zd_tickets_with_csat_higher_than_4_pct,
        s.odp_total_number_of_eor,
        s.odp_total_number_of_gp,
        s.total_number_of_eor_ees_handled_per_prm,
        s.total_number_of_gp_ees_handled_per_prm,
        s.total_number_of_risk_events,


        -- Booleans


        -- Dates
        s.reporting_week,
        s.reporting_created_at,

        -- Timestamps


        -- JSON/Lists
        listagg(distinct su.profile_email, ', ') as assigned_prm_emails,
        listagg(case when ca.assigned_role = 'Payroll Regional Lead' then ca.assigned_email end, ', ') as assigned_regional_leads_list,
        listagg(case when ca.assigned_role = 'Payroll Team Lead' then ca.assigned_email end, ', ') as assigned_team_leads_list
        --count(distinct pc.country_code) as country_assigned,
        --coalesce(1.0 / nullif(count(distinct pc.country_code), 0), 0) as prm_capacity_per_country

    from submissions as s
        left join slack_users as su
            on s.assigned_prms_slack_id = su.slack_user_id
        left join country as c
            on s.country_name = c.webflow_name
        left join roles as r
            on c.alpha_2 = r.country_code
        left join country_assignments as ca
            on
                r.assignment_id = ca.assignment_id
                and r.country_code = ca.country_code
    --left join prms_capacity as pc
    --    on ca.admin_profile_id = pc.admin_profile_id
    group by all

)

select *
from final
