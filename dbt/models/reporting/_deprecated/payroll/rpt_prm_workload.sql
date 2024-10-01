-- rpt_prm_workload.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly'],
    enabled = false
) }}

with dim_date as (
    select distinct date_trunc(month, date_time) as date_month
    from {{ ref('dim_date') }}
    where
        date >= '2023-01-01'
        and date <= current_date()
),

master_country_teams as (
    select
        m.country_code,
        dc.name as country_name,
        m.prm,
        m.prm_back_up,
        (coalesce(length(m.prm), 0) - coalesce(length(replace(m.prm, ',', '')), 0) + iff(m.prm is null, 0, 1)) as prm_number,
        m.payroll_regional_lead as payroll_regional_lead_email,
        dim_date.date_month,
        iff(dim_date.date_month = date_trunc(month, current_date()), prm_number, null) as count_prm
    from {{ ref('master_country_teams') }} as m
        left join {{ ref('dim_country') }} as dc on m.country_code = dc.alpha_2
        cross join dim_date
),

active_eor_payrolls as (
    select distinct
        d.date,
        p.eor_contract_id
    from {{ ref('eor_payrolls_snapshot') }} as p
        inner join {{ ref('dim_date') }} as d
            on d.date between p.start_at and p.ends_at
    where
        p.status in ('completed', 'locked', 'active')
        and p.deleted_at is null
        and p.eor_contract_id is not null
),

eor_volume as (
    select
        fc.country as country_code,
        date_trunc('month', aca.date) as date_month,
        count(distinct aca.contract_id) as count_of_eors
    from
        {{ ref('int_contract_activity_daily') }} as aca
        inner join {{ ref('int_contracts') }} as fc
            on aca.contract_oid = fc.contract_oid
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on aca.contract_id = ec.contract_id
        left join active_eor_payrolls as p
            on
                ec.eor_contract_id = p.eor_contract_id
                and aca.date = p.date
    where
        aca.date >= '2023-01-01'
        and aca.date <= current_date
        and aca.contract_type_main = 'eor'
        and aca.is_active_on_date = true
        and aca.is_month_last_day_or_now = 1
        and (
            p.eor_contract_id is not null
            or ((case when p.eor_contract_id is not null then 1 else 0 end) = 0)
        )
    group by
        1, 2
),

global_payroll as (
    select
        date_trunc(month, gpa.date) as date_month,
        ee.country_code,
        count(distinct gpa.contract_oid) as count_gp_active_contracts,
        count(distinct gpa.client_legal_entity_id) as count_gp_active_entities
    from
        {{ ref('int_contract_activity_daily') }} as gpa
        left join {{ ref('dim_gp_entities') }} as ee
            on gpa.client_legal_entity_id = ee.payroll_legal_entity_id
    where gpa.is_active_on_date = true
    group by 1, 2
),

tickets as (
    select
        date_trunc('month', zd_chatloads_per_active.month) as date_month,
        tickets.custom_country as country,
        sum(zd_chatloads_per_active.ticket_counts) as count_monthly_zd_tickets
    from
        {{ ref('zendesk_support_deel__tickets') }} as tickets
        left join {{ ref('zendesk_support_deel__tickets_support_rate') }} as zd_chatloads_per_active
            on tickets.ticket_id = zd_chatloads_per_active.ticket_id
    where
        zd_chatloads_per_active.month >= '2023-01-01' and zd_chatloads_per_active.month <= current_date()
        and zd_chatloads_per_active.domain_product_team_mapping = 'Payroll'
        and tickets.status != 'deleted'
    group by
        1, 2
),

off_cycle as (
    select
        date_trunc('month', eor_offcycle_payroll_requests.submitted_at) as date_month,
        eor_offcycle_payroll_requests.employment_country as country_code,
        count(*) as monthly_off_cycles_count
    from
        {{ ref('eor_offcycle_payroll_requests') }}
    where
        eor_offcycle_payroll_requests.submitted_at >= '2023-01-01'
        and eor_offcycle_payroll_requests.submitted_at <= current_date()
    group by
        1, 2
),

csat_table as (
    select
        date_trunc('month', tickets_history_fact.solved) as date_month,
        employee_country.alpha_2 as country_code,
        avg(sat_rat.l2_csat_score) as avg_l2_csat_score,
        count(distinct case when sat_rat.l2_csat_score in ('4', '5') then tickets.ticket_id end)
        / nullif(coalesce(sum(case when sat_rat.l2_csat_score is not null then 1 else 0 end), 0), 0) as avg_l2_csat_score_positive
    from
        {{ ref('zendesk_support_deel__tickets') }} as tickets
        left join {{ ref('zendesk_support_deel__users') }} as requester
            on tickets.requester_id = requester.user_id
        left join {{ ref('zendesk_support_deel__tickets_history_fact') }} as tickets_history_fact
            on tickets.ticket_id = tickets_history_fact.ticket_id
        left join {{ ref('zendesk_support_deel__satisfaction_rating') }} as sat_rat
            on tickets.ticket_id = sat_rat.ticket_id
        left join {{ ref('zendesk_support_deel__groups') }} as groups
            on tickets.group_id = groups.group_id
        left join {{ ref('dim_country') }} as employee_country
            on tickets.custom_employee_country = employee_country.zendesk_employee_country
    where
        (tickets.custom_root_cause_support) like 'eor%'
        and (
            tickets.custom_root_cause_support not like '%terminations%'
            and tickets.custom_root_cause_support not like '%onboarding%'
            and tickets.custom_root_cause_support not like '%offboarding%'
            or tickets.custom_root_cause_support is null
        )

        and (
            tickets.custom_root_cause_employee_experience_ != 'promo/spam'
            or tickets.custom_root_cause_employee_experience_ is null
        )

        and (
            tickets.all_tags_aggregated not like '%alicia^_auto^_closed%' escape '^'
            and tickets.all_tags_aggregated not like '%gabriella^_auto^_closed%' escape '^'
            and tickets.all_tags_aggregated not like '%auto^_closed%' escape '^'
            and tickets.all_tags_aggregated not like '%ex^_email^_auto^_closed%' escape '^'
            and tickets.all_tags_aggregated not like '%email^_auto^_closed%' escape '^'
            and tickets.all_tags_aggregated not like '%closed^_by^_merge%' escape '^'
            and tickets.all_tags_aggregated not like '%autoclosedmt103%'
            and tickets.all_tags_aggregated not like '%hellosign^_confirmations%' escape '^'
            and tickets.all_tags_aggregated not like '%sapra^_confirmations%' escape '^'
            and tickets.all_tags_aggregated not like '%deescalate^_to^_support%' escape '^'
            or tickets.all_tags_aggregated is null
        )

        and (tickets.status = 'solved' or tickets.status = 'closed')

        and tickets_history_fact.solved >= '2023-01-01' and tickets_history_fact.solved <= current_date()

        and (requester.email not in (
            'no-reply@zenefits.com', 'noreply@zenefits.com',
            '30procentteam@ttt-group.com', 'membership.umatter@unisuregroup.com',
            'ejecutivocuenta1.bogota@omnisalud.co', 'info.umatter@unisuregroup.com',
            'support@wealthsimple.com'
        ))

        and groups.name = 'Payroll'
        and (tickets.status = 'deleted') = false
        and requester.email not like '%hellosign%'
        and requester.email not like '%atlanticare%'
        and requester.email not like '%omnisalud%'
        and requester.email not like '%unisure%'
        and requester.email not like '%wealthsimple%'
        and requester.email not like '%median.pt%'
        and requester.email not like '%thanksben%'
        and requester.email is not null
    group by 1, 2
),

zendesk_tpt as (
    select
        date_trunc('month', zendesk_agg_daily_backlog.d_date) as date_month,
        employee_country.zendesk_employee_country,
        coalesce(sum(iff(zendesk_agg_daily_backlog.is_tpt_sla_breached, 1, 0)), 0) as count_zd_sla_tpt_breaches
    from
        {{ ref('zendesk_support_deel__daily_activity') }} as zendesk_agg_daily_backlog
        left join {{ ref('zendesk_support_deel__tickets') }} as tickets
            on zendesk_agg_daily_backlog.ticket_id = tickets.ticket_id
        left join {{ ref('dim_country') }} as employee_country
            on tickets.custom_employee_country = employee_country.zendesk_employee_country
    where
        (
            (
                (zendesk_agg_daily_backlog.d_date) >= '2023-01-01'
                and (zendesk_agg_daily_backlog.d_date) <= current_date()
            )
        )
        and zendesk_agg_daily_backlog.group_assigned_category = 'Payroll'
        and (
            not ((to_date(tickets.first_escalated_at)) is not null)
            or ((to_date(tickets.first_escalated_at)) is null)
        )
        and (
            (
                (tickets.all_tags_aggregated) not like '%pop^_request^_dlocal%' escape '^'
                and (tickets.all_tags_aggregated) not like '%escalated^_tol^_l2^_support%' escape '^'
                and (tickets.all_tags_aggregated) not like '%nium%'
                and (tickets.all_tags_aggregated) not like '%passport^_shipping%' escape '^'
                and (tickets.all_tags_aggregated) not like '%finance%'
                and (tickets.all_tags_aggregated) not like '%sent^_to^_bop%' escape '^'
                and (tickets.all_tags_aggregated) not like '%escalating^_to^_mobility%' escape '^'
                and (tickets.all_tags_aggregated) not like '%long^_conversation%' escape '^'
            )
            or (tickets.all_tags_aggregated) is null
        )
    group by
        1, 2
),

l2_country_pods as (
    select
        dim_country_1.alpha_2 as country_code,
        date_trunc(month, db.d_date) as d_date_month,
        db.group_assigned,
        case
            when db.group_assigned = 'UAE L2 Support' then 'United Arab Emirates'
            when db.group_assigned = 'UK L2 Support' then 'United Kingdom'
            when db.group_assigned = 'USA L2 Support' then 'United States'
            else trim(replace(db.group_assigned, 'L2 Support', '')) end
            as name_clean,
        true as is_l2_country_pods
    from {{ ref('zendesk_support_deel__daily_activity') }} as db
        left join {{ ref('dim_country') }} as dim_country_1
            on lower(name_clean) = lower(dim_country_1.name)
    where db.group_assigned_category = 'L2 Support'
    group by 1, 2, 3
),

gp_onboarding as (
    select
        date_trunc(month, current_date()) as date_month,
        project_country_code,
        count(distinct organization_id) as count_gp_organization_onboarding,
        sum(project_employees_onboarded) as count_gp_employees_onboarding
    from {{ ref('vitally_projects_api') }}
    where
        is_project_active = true
        and project_category_id = 'cbdddb48-6774-438f-b6a6-a3256d815e0d'
    group by 1, 2
),


final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['mct.country_name', 'mct.date_month']) }} as date_country_key,
        -- Strings
        mct.country_code,
        mct.country_name,
        iff(mct.date_month = date_trunc(month, current_date()), mct.payroll_regional_lead_email, null) as payroll_regional_lead_email,
        null as icp_country_status,
        -- Numerics
        mct.count_prm,
        t.count_monthly_zd_tickets,
        ev.count_of_eors,
        gp.count_gp_active_contracts,
        gp.count_gp_active_entities,
        gp_onboarding.count_gp_employees_onboarding,
        gp_onboarding.count_gp_organization_onboarding,
        oc.monthly_off_cycles_count,
        zd.count_zd_sla_tpt_breaches,
        csat.avg_l2_csat_score_positive,
        -- Booleans
        cp.is_l2_country_pods,
        -- Dates
        mct.date_month
    from
        master_country_teams as mct
        left join eor_volume as ev
            on
                mct.country_code = ev.country_code
                and mct.date_month = ev.date_month

        left join global_payroll as gp --we still have to learn to do the historical data from it
            on
                mct.country_code = gp.country_code
                and mct.date_month = gp.date_month

        left join tickets as t
            on
                lower(mct.country_name) = lower(t.country)
                and mct.date_month = t.date_month
        --and mct.date_month::date = t.date_month::date

        left join off_cycle as oc
            on
                mct.country_code = oc.country_code
                and mct.date_month = oc.date_month

        left join csat_table as csat
            on
                mct.country_code = csat.country_code
                and mct.date_month = csat.date_month

        left join zendesk_tpt as zd
            on
                lower(mct.country_name) = lower(zd.zendesk_employee_country)
                and mct.date_month = zd.date_month

        left join l2_country_pods as cp
            on
                mct.country_code = cp.country_code
                and mct.date_month = cp.d_date_month

        left join gp_onboarding
            on
                mct.country_code = gp_onboarding.project_country_code
                and mct.date_month = gp_onboarding.date_month
)

select *
from final
