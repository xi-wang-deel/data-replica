-- fact_payroll_features_adoption.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with dim_date as (
    select distinct date as date
    from {{ ref('dim_date') }}
    where date between '2022-01-01' and current_date()
),

/*
  CTEs for cumulative sum of distinct entities per day
*/

active_gp_entities as (
    select
        date,
        count(distinct payroll_legal_entity_id) as count_active_gp_entities
    from {{ ref('fact_payroll_entities_activity') }}
    where experience_type = 'GP'
    group by 1
),

active_eor_entities as (
    select
        date,
        count(distinct payroll_legal_entity_id) as count_active_eor_entities
    from {{ ref('fact_payroll_entities_activity') }}
    where experience_type = 'EOR'
    group by 1
),

gp_entities_created as (
    select
        created_at::date as entity_created_date,
        count(distinct payroll_legal_entity_id) as count_gp_entities
    from {{ ref('dim_gp_entities') }}
    group by 1
),

/* CTEs with features data */

/* Payroll report item templates feature */

feature_template as (
    select
        payroll_legal_entity_id,
        min(template_created_at::date) as template_created_date
    from {{ ref('int_gp_report_template_rows') }}
    group by 1
),


agg_feature_template as (
    select
        t.template_created_date,
        count(distinct t.payroll_legal_entity_id) as count_gp_entities_template_created
    from feature_template as t
    group by 1
),

cum_feature_template as (
    select
        dim_date.date,
        sum(agg_feature_template.count_gp_entities_template_created) over (order by dim_date.date) as cum_gp_entities_template_created
    from dim_date
        left join agg_feature_template
            on dim_date.date = agg_feature_template.template_created_date
),

adoption_feature_template as (
    select
        cft.date,
        round(cft.cum_gp_entities_template_created / gpe.count_active_gp_entities, 4) as adoption_rate,
        cft.cum_gp_entities_template_created as adoption_rate_numerator,
        gpe.count_active_gp_entities as adoption_rate_denominator,
        'Payroll Report Item Template' as feature_name,
        'GP Entities Adopted Feature Template' as adoption_metric_name,
        'client' as feature_users,
        'GTM-19034' as gtm_epic,
        'GTM-21548' as gtm_data_task,
        0 as ops_hours_saved
    from cum_feature_template as cft
        left join active_gp_entities as gpe
            on cft.date = gpe.date
),



/* G2N Item Variances Features */
variances as (
    select *
    from {{ ref('fact_g2n_report_item_variances') }}
),


variances_explained as (
    select
        c.payroll_legal_entity_id,
        min(v.variance_explanation_created_at::date) as first_variance_explained_date
    from variances as v
        left join {{ ref('fact_payroll_cycles') }} as c
            on v.payroll_event_id = c.payroll_event_id
    group by 1
),

agg_ve as (
    select
        first_variance_explained_date,
        count(distinct payroll_legal_entity_id) as count_entities_adopted_variance_explained
    from variances_explained
    group by 1
),

cum_variances_explained as (
    select
        dim_date.date,
        sum(agg_ve.count_entities_adopted_variance_explained) over (order by dim_date.date) as cum_entities_adopted_variance_explained
    from dim_date
        left join agg_ve
            on dim_date.date = agg_ve.first_variance_explained_date
),

adoption_variance_explained as (
    select
        cve.date,
        round(cve.cum_entities_adopted_variance_explained / ee.count_active_eor_entities, 4) as adoption_rate,
        cve.cum_entities_adopted_variance_explained as adoption_rate_numerator,
        ee.count_active_eor_entities as adoption_rate_denominator,
        'EOR G2N Variances Explanation' as feature_name,
        'EOR Entities Adopted Variances Explanation' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-36583' as gtm_epic,
        'GTM-36587' as gtm_data_task,
        0 as ops_hours_saved
    from cum_variances_explained as cve
        left join active_eor_entities as ee
            on cve.date = ee.date
),

auto_explain_monthly as (
    select
        date_trunc('month', variance_explanation_created_at) as month_explained,
        count(distinct g2n_report_item_variance_id) as count_variance_explained,
        count(distinct case when is_automated_explanation = true then g2n_report_item_variance_id end) as count_variance_suggested
    from variances
    where variance_explanation_created_at is not null
    group by 1
),

adoption_auto_explanation_monthly as (
    select
        d.date,
        round(f.count_variance_suggested / f.count_variance_explained, 4) as adoption_rate,
        f.count_variance_suggested as adoption_rate_numerator,
        f.count_variance_explained as adoption_rate_denominator,
        'EOR G2N Variances Explanation' as feature_name,
        'Monthly Automated Variances Explanation Adoption' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-38276' as gtm_epic,
        'GTM-38304' as gtm_data_task,
        0 as ops_hours_saved
    from dim_date as d
        left join auto_explain_monthly as f
            on date_trunc('month', d.date) = f.month_explained
),

/* EOR Payroll Calendar*/

eor_calendar as (
    select
        pe.payroll_legal_entity_id,
        min(pc.created_at::date) as first_calendar_created_at
    from {{ ref('int_payroll_events') }} as pe
        left join {{ ref('stg_deel_employment__payroll_calendar') }} as pc
            on pe.payroll_calendar_id = pc.payroll_calendar_id
    where pe.experience_type = 'EOR'
    group by 1
),

agg_eor_calendar as (
    select
        first_calendar_created_at,
        count(distinct payroll_legal_entity_id) as count_entities_adopted_eor_calendar
    from eor_calendar
    group by 1
),

cum_eor_calendar as (
    select
        dim_date.date,
        sum(agg_eor_calendar.count_entities_adopted_eor_calendar) over (order by dim_date.date) as cum_entities_adopted_eor_calendar
    from dim_date
        left join agg_eor_calendar
            on dim_date.date = agg_eor_calendar.first_calendar_created_at
),

adoption_eor_calendar as (
    select
        cec.date,
        round(cec.cum_entities_adopted_eor_calendar / ee.count_active_eor_entities, 4) as adoption_rate,
        cec.cum_entities_adopted_eor_calendar as adoption_rate_numerator,
        ee.count_active_eor_entities as adoption_rate_denominator,
        'EOR Payroll Calendar' as feature_name,
        'EOR Payroll Calendar Adoption' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-31218' as gtm_epic,
        'GTM-38533' as gtm_data_task,
        0 as ops_hours_saved
    from cum_eor_calendar as cec
        left join active_eor_entities as ee
            on cec.date = ee.date
),

/* Funding Request based on Liabilities Report */

funding_request as (
    select
        les.legal_entity_id,
        max(les.created_at::date) as created_date
    from {{ ref('stg_deel_public__legal_entity_settings') }} as les
        left join {{ ref('dim_gp_entities') }} as gpe
            on les.legal_entity_id = gpe.payroll_legal_entity_id
    where
        1 = 1
        and les.key = 'IS_THIRD_PARTY_FUNDING_ENABLED'
        and gpe.is_deactivated_entity = false
        and gpe.first_regular_payroll_cycle_generated_at < current_date()
    group by 1
),

sum_funding_request as (
    select
        created_date,
        count(distinct legal_entity_id) as count_entities
    from funding_request
    group by 1
),

cum_sum_funding_request as (
    select distinct
        dim_date.date,
        sum_funding_request.count_entities,
        sum(sum_funding_request.count_entities) over (order by dim_date.date) as cum_sum
    from dim_date
        left join sum_funding_request on dim_date.date = sum_funding_request.created_date
),

adoption_funding_request as (
    select
        cs.date,
        round(cs.cum_sum / ae.count_active_gp_entities, 4) as adoption_rate,
        cs.cum_sum as adoption_rate_numerator,
        ae.count_active_gp_entities as adoption_rate_denominator,
        'Funding Request Based on Liabilities Report' as feature_name,
        'GP Entities Adopted Funding Request' as adoption_metric_name,
        'client' as feature_users,
        'GTM-20072' as gtm_epic,
        'GTM-20077' as gtm_data_task,
        0 as ops_hours_saved
    from cum_sum_funding_request as cs left join active_gp_entities as ae on cs.date = ae.date
),

/* Reducing Manual Payout Packages Features */
manual_pp as (
    select
        created_at::date as payout_package_created_date,
        count(distinct case when creation_reasons is not null then payout_package_id end) as count_manual_payout_packages,
        count(distinct case when has_been_updated = true then payout_package_id end) as count_updated_payout_packages,
        count(distinct payout_package_id) as count_total_payout_packages
    from {{ ref('stg_deel_employment__payout_packages') }}
    group by 1
),

cum_manual_pp as (
    select
        dim_date.date,
        sum(manual_pp.count_manual_payout_packages) over (order by dim_date.date) as cum_manual_payout_packages,
        sum(manual_pp.count_updated_payout_packages) over (order by dim_date.date) as cum_updated_payout_packages,
        sum(manual_pp.count_total_payout_packages) over (order by dim_date.date) as cum_total_payout_packages
    from dim_date
        left join manual_pp
            on dim_date.date = manual_pp.payout_package_created_date
),

adoption_manual_payout_package as (
    select
        date,
        round(cum_manual_payout_packages / cum_total_payout_packages, 4) as adoption_rate,
        cum_manual_payout_packages as adoption_rate_numerator,
        cum_total_payout_packages as adoption_rate_denominator,
        'Reducing Manual Payout Packages' as feature_name,
        'Manual Payout Packages Rate' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-40006' as gtm_epic,
        'GTM-40006' as gtm_data_task,
        0 as ops_hours_saved
    from cum_manual_pp
),

adoption_updated_payout_package as (
    select
        date,
        round(cum_updated_payout_packages / cum_total_payout_packages, 4) as adoption_rate,
        cum_updated_payout_packages as adoption_rate_numerator,
        cum_total_payout_packages as adoption_rate_denominator,
        'Reducing Manual Payout Packages' as feature_name,
        'Updated Payout Packages Rate' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-39838' as gtm_epic,
        'GTM-39838' as gtm_data_task,
        0 as ops_hours_saved
    from cum_manual_pp
),

/* Data Updates Configuration Adoption */

active_prm as (
    (
        select
            d.date,
            count(distinct e.deel_work_email) as count_prms -- assumption deel_work_email unique per deeler
        from dim_date as d
            inner join {{ ref('dim_prm_cfm_countries') }} as e
                on
                    d.date between e.employee_start_date and coalesce(e.employee_end_date, current_date())
                    and e.manager_type in ('prm', 'prm_backup')
        group by all
    )
),


report_created as (
    select
        r.*,
        p.name,
        replace(lower(p.email), '+prm', '') as created_by_email,
        ide.job_title as completed_by_title,
        ide.department,
        coalesce(prm.deel_work_email is not null, false) as is_prm

    from {{ ref('stg_deel_public__ready_reports_templates') }} as r
        left join {{ ref('stg_deel_public__profile') }} as p
            on r.created_by_user_id = p.user_id
        left join {{ ref('int_deel_employees') }} as ide
            on p.profile_id = ide.deel_profile_id
        left join {{ ref('dim_prm_cfm_countries') }} as prm
            on
                replace(lower(p.email), '+prm', '') = prm.deel_work_email
                and prm.manager_type ilike 'prm%'
),


prm_adopted_data_change_report as (
    select
        created_at::date as report_template_created_at,
        count(distinct case when is_prm = true then created_by_user_id end) as count_prm_adopted
    from report_created
    group by 1
),

cum_data_change_report as (
    select
        dim_date.date,
        sum(pr.count_prm_adopted) over (order by dim_date.date) as cum_prm_adopted_data_change_report
    from dim_date
        left join prm_adopted_data_change_report as pr
            on dim_date.date = pr.report_template_created_at
),

adoption_data_change_report as (
    select
        cr.date,
        round(cr.cum_prm_adopted_data_change_report / p.count_prms, 4) as adoption_rate,
        cr.cum_prm_adopted_data_change_report as adoption_rate_numerator,
        p.count_prms as adoption_rate_denominator,
        'Data Updates Configuration' as feature_name,
        'PRMs Adopted Data Updates Configuration' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-28577' as gtm_epic,
        'GTM-28577' as gtm_data_task,
        0 as ops_hours_saved
    from cum_data_change_report as cr
        left join active_prm as p on cr.date = p.date
),
/* QA Balancing Flag for GP and EOR */

active_cycles as (
    select
        date_trunc('month', cycle_start_date) as cycle_start_month,
        count(distinct case when experience_type = 'GP' then payroll_event_id end) as count_gp_cycles,
        count(distinct case when experience_type = 'EOR' then payroll_event_id end) as count_eor_cycles
    from {{ ref('fact_payroll_cycles') }}
    group by 1
),

active_cycles_adj as (
    select
        cycle_start_month,
        iff(cycle_start_month < date_trunc('month', current_date()), count_gp_cycles, lag(count_gp_cycles) over (order by cycle_start_month))
            as count_gp_cycles,
        iff(cycle_start_month < date_trunc('month', current_date()), count_eor_cycles, lag(count_eor_cycles) over (order by cycle_start_month))
            as count_eor_cycles
    from active_cycles
),

flag_triggered as (
    select
        payroll_event_id,
        min(case when flag_type = 'trigger_gp_balancing' then created_at::date end) as gp_flag_date,
        min(case when flag_type = 'trigger_eor_balancing' then created_at::date end) as eor_flag_date

    from {{ ref('payroll_qa_flags') }}
    group by 1
),

agg_flag_cycles as (
    select
        date_trunc('month', c.cycle_start_date) as cycle_start_month,
        count(distinct case when c.experience_type = 'GP' and t.gp_flag_date is null then c.payroll_event_id end) as count_cycles_no_gp_flag,
        count(distinct case when c.experience_type = 'EOR' and t.eor_flag_date is null then c.payroll_event_id end) as count_cycles_no_eor_flag

    from {{ ref('fact_payroll_cycles') }} as c
        left join flag_triggered as t
            on c.payroll_event_id = t.payroll_event_id
    where c.cycle_start_date <= current_date()
    group by 1
),

agg_flag_cycles_adj as (

    select
        cycle_start_month,
        iff(
            cycle_start_month < date_trunc('month', current_date()),
            count_cycles_no_gp_flag,
            lag(count_cycles_no_gp_flag) over (order by cycle_start_month)
        ) as count_cycles_no_gp_flag,
        iff(
            cycle_start_month < date_trunc('month', current_date()),
            count_cycles_no_eor_flag,
            lag(count_cycles_no_eor_flag) over (order by cycle_start_month)
        ) as count_cycles_no_eor_flag
    from agg_flag_cycles
),

cycles_no_gp_balancing_flag as (
    select
        d.date,
        round(f.count_cycles_no_gp_flag / c.count_gp_cycles, 4) as adoption_rate,
        f.count_cycles_no_gp_flag as adoption_rate_numerator,
        c.count_gp_cycles as adoption_rate_denominator,
        'GP Balancing Flag' as feature_name,
        'Monthly GP Cycles w/o Balancing Flag' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-37204' as gtm_epic,
        'GTM-37204' as gtm_data_task,
        0 as ops_hours_saved
    from dim_date as d
        left join agg_flag_cycles_adj as f
            on date_trunc('month', d.date) = f.cycle_start_month
        left join active_cycles_adj as c
            on date_trunc('month', d.date) = c.cycle_start_month

),

cycles_no_eor_balancing_flag as (
    select
        d.date,
        round(f.count_cycles_no_eor_flag / nullif(c.count_eor_cycles, 0), 4) as adoption_rate,
        f.count_cycles_no_eor_flag as adoption_rate_numerator,
        c.count_eor_cycles as adoption_rate_denominator,
        'EOR Balancing Flag' as feature_name,
        'Monthly EOR Cycles w/o Balancing Flag' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-40960' as gtm_epic,
        'GTM-42388' as gtm_data_task,
        0 as ops_hours_saved
    from dim_date as d
        left join agg_flag_cycles_adj as f
            on date_trunc('month', d.date) = f.cycle_start_month
        left join active_cycles_adj as c
            on date_trunc('month', d.date) = c.cycle_start_month

),

/* Improve GP Reports - CSAT */

org as (
    select
        global_payroll_last_enabled_at::date as date,
        count(distinct organization_id) as count_org

    from {{ ref('dim_organization') }}
    where is_global_payroll_enabled = true
    group by 1
),

cum_org as (
    select
        dim_date.date,
        sum(org.count_org) over (order by dim_date.date) as cum_gp_orgs
    from dim_date
        left join org
            on dim_date.date = org.date
),

csat as (
    select
        p.last_organization_id as organization_id,
        min(c.created_at::date) as first_csat_date

    from {{ ref('fact_csat_ratings') }} as c
        left join
            {{ ref('dim_profile') }} as p
            on c.profile_id = p.profile_id
    where c.team_name = 'global_payroll'
    group by 1
),

agg_csat as (
    select
        first_csat_date,
        count(distinct organization_id) as count_org_csat
    from csat
    group by 1
),

cum_csat as (
    select distinct
        dim_date.date,
        sum(agg_csat.count_org_csat) over (order by dim_date.date) as cum_org_csat
    from dim_date
        left join agg_csat on dim_date.date = agg_csat.first_csat_date
),


adoption_orgin_submitted_csat as (
    select
        c.date,
        round(c.cum_org_csat / o.cum_gp_orgs, 4) as adoption_rate,
        c.cum_org_csat as adoption_rate_numerator,
        o.cum_gp_orgs as adoption_rate_denominator,
        'Improve GP Reports Measurements - CSAT' as feature_name,
        'GP Organizations Submitted CSAT Reviews Rate' as adoption_metric_name,
        'client' as feature_users,
        'GTM-28700' as gtm_epic,
        'GTM-28700' as gtm_data_task,
        0 as ops_hours_saved
    from cum_csat as c
        left join cum_org as o
            on c.date = o.date
),

/* Entity Role Level Permissions */

role_permission as (
    select
        legal_entity_id,
        min(permission_created_at::date) as first_permission_created_date
    from {{ ref('fact_payroll_entity_roles_permission') }}
    group by 1
),

agg_role_permission as (
    select
        first_permission_created_date,
        count(distinct legal_entity_id) as count_gp_entities_created_permission
    from role_permission
    group by 1
),

cum_role_permission as (
    select
        dim_date.date,
        sum(a.count_gp_entities_created_permission) over (order by dim_date.date) as cum_gp_entities_created_permission
    from dim_date
        left join agg_role_permission as a
            on dim_date.date = a.first_permission_created_date
),

adoption_role_permission as (
    select
        crp.date,
        round(crp.cum_gp_entities_created_permission / gpe.count_active_gp_entities, 4) as adoption_rate,
        crp.cum_gp_entities_created_permission as adoption_rate_numerator,
        gpe.count_active_gp_entities as adoption_rate_denominator,
        'Entity Role Level Permission' as feature_name,
        'Entity Role Level Permission Adoption Rate' as adoption_metric_name,
        'client' as feature_users,
        'GTM-44797' as gtm_epic,
        'GTM-44797' as gtm_data_task,
        0 as ops_hours_saved
    from cum_role_permission as crp
        left join active_gp_entities as gpe
            on crp.date = gpe.date
),

/* Multi PGs */

payroll_settings_activity as (
    select
        psa.calendar_date as date,
        count(distinct case when psa.is_last_active_day = false then psa.payroll_legal_entity_id end) as count_entities,
        count(
            distinct case when psa.has_entity_several_active_settings = true and psa.is_last_active_day = false then psa.payroll_legal_entity_id end
        ) as count_entities_multi_pg
    from {{ ref('int_payroll_settings_activity_daily') }} as psa
        inner join {{ ref('stg_deel_employment__payroll_settings') }} as ps
            on psa.payroll_settings_id = ps.payroll_settings_id
    where
        ps.experience_type = 'GP'
    group by 1
),

adoption_multi_pgs as (
    select
        date,
        round(count_entities_multi_pg / count_entities, 4) as adoption_rate,
        count_entities_multi_pg as adoption_rate_numerator,
        count_entities as adoption_rate_denominator,
        'Multi Payroll Groups' as feature_name,
        'Multi Payroll Groups Adoption Rate' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-38656' as gtm_epic,
        'GTM-38656' as gtm_data_task,
        -- Note: Hard to estimate OHS at the moment so will keep it empty for now
        -- POC for estimation: irene.fanton@deel.com
        0 as ops_hours_saved
    from payroll_settings_activity

),

/* Auto-approval Termination */

auto_approval_termination as (
    select
        termination_created_at::date as date,
        count(termination_id) as count_terminations,
        count(case when hris_is_auto_approved then termination_id end) as count_auto_approved,
        -- Ops Hours Saved: It used to take 4 minutes to process terminations manually and now it is automatic
        -- POC for estimation: irene.fanton@deel.com
        count_auto_approved * 4 as minutes_manual_processing,
        count_auto_approved * 0.01 as minutes_auto_approval,
        (minutes_manual_processing - minutes_auto_approval) / 60 as ops_hours_saved
    from {{ ref('fact_contract_terminations') }}
    where
        -- Include only terminations that have been reviewed and approved
        hris_termination_state = 'CONFIRMED'
        -- Exclude cancelled terminations
        and hris_termination_status in ('EXECUTED', 'PENDING', 'REQUESTED')
        -- Filter for GP contracts only
        and contract_type_main = 'gp'
    group by 1
),

adoption_auto_approval_termination as (
    select
        date,
        round(count_auto_approved / count_terminations, 4) as adoption_rate,
        count_auto_approved as adoption_rate_numerator,
        count_terminations as adoption_rate_denominator,
        'Auto-approval Termination' as feature_name,
        'Auto-approval Termination Adoption Rate' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-68019' as gtm_epic,
        'GTM-68019' as gtm_data_task,
        ops_hours_saved
    from auto_approval_termination
),

/* Third Party Entities Mapping */

third_party as (
    select
        third_party_id,
        min(created_at::date) as third_party_created_date
    from {{ ref('int_third_parties') }}
    -- excluding INTERNAL third party - Net Salaries
    where third_party_type = 'EXTERNAL'
    group by 1
),

agg_third_party as (
    select
        third_party_created_date,
        count(distinct third_party_id) as count_third_parties_created
    from third_party
    group by 1
),

third_party_mapped as (
    select
        map.third_party_id,
        min(map.entity_mapping_created_at::date) as third_party_mapped_date
    from {{ ref('fact_third_party_entity_mappings') }} as map
        left join {{ ref('int_third_parties') }} as tp
            on map.third_party_id = tp.third_party_id
    -- excluding INTERNAL third party - Net Salaries
    where tp.third_party_type = 'EXTERNAL'
    group by 1
),

agg_tp_mapped as (
    select
        third_party_mapped_date,
        count(distinct third_party_id) as count_third_parties_mapped
    from third_party_mapped
    group by 1
),

third_party_combo as (
    select
        dim_date.date,
        sum(tp.count_third_parties_created) over (order by dim_date.date) as cum_third_parties_created,
        sum(m.count_third_parties_mapped) over (order by dim_date.date) as cum_third_parties_mapped
    from dim_date
        left join agg_third_party as tp
            on dim_date.date = tp.third_party_created_date
        left join agg_tp_mapped as m
            on dim_date.date = m.third_party_mapped_date
),

third_party_mapping_final as (
    select
        date,
        round(cum_third_parties_mapped / cum_third_parties_created, 4) as adoption_rate,
        cum_third_parties_mapped as adoption_rate_numerator,
        cum_third_parties_created as adoption_rate_denominator,
        'Third Party Entity Mapping' as feature_name,
        'Cumulative Third Party Mapped Rate' as adoption_metric_name,
        'client' as feature_users,
        'GTM-60916' as gtm_epic,
        'DTSD-2179' as gtm_data_task,
        0 as ops_hours_saved
    from third_party_combo
),

/* Payroll Implementation Tracker */

pit_monday_entities_count as (
    select
        created_at::date as entity_created_date,
        count(case when payroll_implementation_tracker_board_id is not null then payroll_legal_entity_id end) as count_entities_with_monday
    from {{ ref('dim_gp_entities') }}
    group by 1
),

cum_pit_monday_adoption as (
    select
        d.date,
        sum(coalesce(gec.count_gp_entities, 0)) over (order by d.date rows between unbounded preceding and current row) as cumulative_count_entities,
        sum(coalesce(pme.count_entities_with_monday, 0))
            over (order by d.date rows between unbounded preceding and current row)
            as cumulative_count_entities_with_monday
    from dim_date as d
        left join gp_entities_created as gec
            on d.date = gec.entity_created_date
        inner join pit_monday_entities_count as pme
            on gec.entity_created_date = pme.entity_created_date
    where
        -- Feature released on 1st week of Jan 2025
        d.date >= '2024-12-30'
),

adoption_pit_monday as (
    select
        date,
        round(cumulative_count_entities_with_monday / nullif(cumulative_count_entities, 0), 4) as adoption_rate,
        cumulative_count_entities_with_monday as adoption_rate_numerator,
        cumulative_count_entities as adoption_rate_denominator,
        'Payroll Implementation Tracker' as feature_name,
        'Payroll Implementation Tracker Adoption Rate' as adoption_metric_name,
        'client' as feature_users,
        'GTM-30339' as gtm_epic,
        'GTM-30339' as gtm_data_task,
        -- Note: Hard to estimate OHS at the moment so will keep it empty for now
        -- POC for estimation: irene.fanton@deel.com
        0 as ops_hours_saved
    from cum_pit_monday_adoption
),

/* Self-service GP Activation */

-- All Product Types
payroll_activation_events as (
    select
        event_at::date as activated_date,
        payroll_product,
        -- If is_deel_internal = false it means the Client activated GP
        -- Entity ID was added after release date so we fallback to counting event_uuid instead
        count(distinct case when is_deel_internal = false then coalesce(entity_id::varchar, event_uuid) end)
            as count_entities_self_service_activated,
        count(distinct coalesce(entity_id::varchar, event_uuid)) as count_entities_activated
    from {{ ref('int_amplitude_events') }}
    where
        event_type = 'Payroll Activation - Finish Payroll Activation'
    group by 1, 2
),

adoption_self_service_payroll_activation as (
    select
        d.date,
        round(sum(pa.count_entities_self_service_activated) / nullif(sum(pa.count_entities_activated), 0), 4) as adoption_rate,
        sum(pa.count_entities_self_service_activated) as adoption_rate_numerator,
        sum(pa.count_entities_activated) as adoption_rate_denominator,
        'Self-service Payroll Activation' as feature_name,
        'Self-service Payroll Activation Adoption Rate' as adoption_metric_name,
        'client' as feature_users,
        'GTM-48034' as gtm_epic,
        'GTM-59910' as gtm_data_task,
        -- Note: Hard to estimate OHS at the moment so will keep it empty for now
        -- POC for estimation: irene.fanton@deel.com
        0 as ops_hours_saved
    from dim_date as d
        left join payroll_activation_events as pa
            on d.date = pa.activated_date
    where
        -- Feature release date
        d.date >= '2024-10-29'
    group by all

    union all

    select
        d.date,
        round(pa.count_entities_self_service_activated / nullif(pa.count_entities_activated, 0), 4) as adoption_rate,
        pa.count_entities_self_service_activated as adoption_rate_numerator,
        pa.count_entities_activated as adoption_rate_denominator,
        'Self-service ' || initcap(pa.payroll_product) || ' Activation' as feature_name,
        'Self-service ' || initcap(pa.payroll_product) || ' Activation Adoption Rate' as adoption_metric_name,
        'client' as feature_users,
        'GTM-48034' as gtm_epic,
        'GTM-59910' as gtm_data_task,
        -- Note: Hard to estimate OHS at the moment so will keep it empty for now
        -- POC for estimation: irene.fanton@deel.com
        0 as ops_hours_saved
    from dim_date as d
        left join payroll_activation_events as pa
            on d.date = pa.activated_date
    where
        -- Feature release date
        d.date >= '2024-10-29'
        and pa.payroll_product is not null

),

/* Mass-Edit Termination */

confirmed_terminations as (
    select
        prm_confirmed_at::date as termination_prm_confirmed_date,
        count(termination_id) as count_confirmed_terminations
    from {{ ref('int_hris_termination_details') }}
    where
        type = 'GLOBAL_PAYROLL'
        and state = 'CONFIRMED'
    group by 1
),

mass_edited_terminations as (
    select
        admin_mass_edited_at::date as termination_admin_mass_edition_date,
        count(termination_id) as count_admin_mass_edited_terminations
    from {{ ref('int_hris_termination_details') }}
    where
        type = 'GLOBAL_PAYROLL'
        and state = 'CONFIRMED'
        and is_admin_mass_edited = true
    group by 1
),

cum_mass_edit_terminations as (
    select
        d.date,
        sum(coalesce(ct.count_confirmed_terminations, 0))
            over (order by d.date rows between unbounded preceding and current row)
            as cumulative_count_confirmed_terminations,
        sum(coalesce(met.count_admin_mass_edited_terminations, 0))
            over (order by d.date rows between unbounded preceding and current row)
            as cumulative_count_admin_mass_edited_terminations,
        -- Ops Hours Saved: It used to take 10 minutes to edit terminations
        -- POC for estimation: irene.fanton@deel.com
        met.count_admin_mass_edited_terminations * 10 as minutes_manual_processing,
        met.count_admin_mass_edited_terminations * 0.01 as minutes_mass_edit,
        (minutes_manual_processing - minutes_mass_edit) / 60 as ops_hours_saved
    from dim_date as d
        left join confirmed_terminations as ct
            on d.date = ct.termination_prm_confirmed_date
        left join mass_edited_terminations as met
            on d.date = met.termination_admin_mass_edition_date
    where
        -- Feature release date
        d.date >= '2025-03-17'
),

adoption_mass_edit_termination as (
    select
        date,
        round(cumulative_count_admin_mass_edited_terminations / nullif(cumulative_count_confirmed_terminations, 0), 4) as adoption_rate,
        cumulative_count_admin_mass_edited_terminations as adoption_rate_numerator,
        cumulative_count_confirmed_terminations as adoption_rate_denominator,
        'Mass-Edit Termination' as feature_name,
        'Mass-Edit Termination Adoption Rate' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-73774' as gtm_epic,
        'GTM-75964' as gtm_data_task,
        ops_hours_saved
    from cum_mass_edit_terminations
),

/* Parallel Run Comparison */

payroll_cycles_created_after_release as (
    select
        pc.payroll_event_created_at::date as payroll_event_created_date,
        pc.payroll_event_id,
        prc.payroll_event_id is not null as is_pararell_run_used
    from {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('fact_parallel_run') }} as prc
            on pc.payroll_event_id = prc.payroll_event_id
    where
        pc.experience_type = 'GP'
        and pc.payroll_event_type = 'PARALLEL'
        and pc.has_embedded_payroll_enabled = 'false'
        and pc.is_soft_gp_enabled = 'false'
        -- Feature release date
        and pc.payroll_event_created_at::date >= '2025-04-10'
),

agg_parallel_run_comparison as (
    select
        d.date,
        count(distinct prc.payroll_event_id) as count_payroll_cycles,
        count(distinct case when prc.is_pararell_run_used = true then prc.payroll_event_id end) as count_payroll_cycles_parallel_run_used,
        -- Ops Hours Saved: It used to take 20 minutes to compare g2n and now it takes 5
        -- POC for estimation: irene.fanton@deel.com
        count_payroll_cycles_parallel_run_used * 20 as minutes_per_cycle_prior_release,
        count_payroll_cycles_parallel_run_used * 5 as minutes_per_cycle_after_release,
        (minutes_per_cycle_prior_release - minutes_per_cycle_after_release) / 60 as ops_hours_saved
    from dim_date as d
        left join payroll_cycles_created_after_release as prc
            on d.date = prc.payroll_event_created_date
    group by 1
),

adoption_parallel_run_comparison as (
    select
        date,
        round(count_payroll_cycles_parallel_run_used / nullif(count_payroll_cycles, 0), 4) as adoption_rate,
        count_payroll_cycles_parallel_run_used as adoption_rate_numerator,
        count_payroll_cycles as adoption_rate_denominator,
        'Parallel Run Validations' as feature_name,
        'Parallel Run Validations Adoption Rate' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-73806' as gtm_epic,
        'GTM-74191' as gtm_data_task,
        ops_hours_saved
    from agg_parallel_run_comparison
),

/* Payroll Parsing Engine */
-- Note: Adding Ops Hours Saved, Feature Adoption will be added after confirmation from PM
-- POC for estimation: irene.fanton@deel.com
parsing_engine_batches as (
    select
        created_at::date as batch_created_day,
        count(distinct legal_entity_id) as count_entities_parsing_engine,
        sum(count_parsed_ids) as sum_parsed_ids,
        sum_parsed_ids * 10 as minutes_manual_parsing,
        sum_parsed_ids * 0.01 as minutes_parsing_engine,
        (minutes_manual_parsing - minutes_parsing_engine) / 60 as ops_hours_saved
    from {{ ref('fact_payroll_parsing_engine_batches') }}
    group by all
),

adoption_parsing_engine as (
    select
        d.date,
        null as adoption_rate,
        coalesce(eb.count_entities_parsing_engine, 0) as adoption_rate_numerator,
        null as adoption_rate_denominator,
        'Payroll Parsing Engine' as feature_name,
        'Payroll Parsing Engine Adoption Rate' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-73766' as gtm_epic,
        'GTM-76499' as gtm_data_task,
        coalesce(eb.ops_hours_saved, 0) as ops_hours_saved
    from dim_date as d
        left join parsing_engine_batches as eb
            on d.date = eb.batch_created_day
),

/* Mass Import Contract Creation */

mass_import_contract_creation as (
    select
        onboarding_completed_at::date as onboarding_completed_day,
        count(distinct case when onboarding_method = 'mass_upload' then contract_oid end) as count_gp_contracts_mass_upload,
        count(distinct contract_oid) as count_gp_contracts
    from {{ ref('dim_gp_employments') }}
    group by all
),

adoption_mass_import_contract_creation as (
    select
        d.date,
        round(coalesce(micc.count_gp_contracts_mass_upload, 0) / nullif(micc.count_gp_contracts, 0), 4) as adoption_rate,
        coalesce(micc.count_gp_contracts_mass_upload, 0) as adoption_rate_numerator,
        coalesce(micc.count_gp_contracts, 0) as adoption_rate_denominator,
        -- Note: Ops Hours Saved will be added after PM's confirmation
        -- POC for estimation: irene.fanton@deel.com
        'Mass Import Contract Creation' as feature_name,
        'Mass Import Contract Creation Adoption Rate' as adoption_metric_name,
        'prm' as feature_users,
        'GTM-73783' as gtm_epic,
        'GTM-78853' as gtm_data_task,
        0 as ops_hours_saved
    from dim_date as d
        left join mass_import_contract_creation as micc
            on d.date = micc.onboarding_completed_day
),

/* Self-serve Payroll Calendar */

auto_approval_rate as (
    select
        pcc.created_at::date as change_requested_date,
        count(distinct pcc.payroll_calendar_change_id) as total_changes_requested,
        count(distinct case when pcc.change_status = 'AUTO_APPROVED' then pcc.payroll_calendar_change_id end) as auto_approved_changes
    from {{ ref('stg_deel_public__payroll_calendar_changes') }} as pcc
    group by all
),

adoption_self_serve_calendar_auto_approval_rate as (
    select
        d.date,
        round(coalesce(aar.auto_approved_changes, 0) / nullif(aar.total_changes_requested, 0), 4) as adoption_rate,
        coalesce(aar.auto_approved_changes, 0) as adoption_rate_numerator,
        coalesce(aar.total_changes_requested, 0) as adoption_rate_denominator,
        'Self-Serve Payroll Calendar' as feature_name,
        'Self-Serve Payroll Calendar Adoption Rate' as adoption_metric_name,
        'client' as feature_users,
        'GTM-91592' as gtm_epic,
        'GTM-91641' as gtm_data_task,
        -- Note: Ops Hours Saved will be added after PM's confirmation
        -- POC for estimation: irene.fanton@deel.com
        0 as ops_hours_saved
    from dim_date as d
        left join auto_approval_rate as aar
            on d.date = aar.change_requested_date
    where
        -- Release date
        d.date >= '2025-07-30'
),

-- Instant EOR features
instant_eor as (
    select
        pe.payroll_legal_entity_id,
        min(mt.created_at::date) as instant_eor_created_date
    from {{ ref('stg_deel_payroll_management_metadata') }} as mt
        left join {{ ref('int_payroll_events') }} as pe
            on mt.entity_id = pe.payroll_event_id
    where mt.key = 'isAutomated'
    group by 1
),

agg_instant_cycle as (
    select
        t.instant_eor_created_date,
        count(distinct t.payroll_legal_entity_id) as count_eor_entities_instant_cycle_created
    from instant_eor as t
    group by 1
),

cum_instant_cycle as (
    select
        dim_date.date,
        sum(agg_instant_cycle.count_eor_entities_instant_cycle_created) over (order by dim_date.date) as cum_eor_entities_instant_cycle_created
    from dim_date
        left join agg_instant_cycle
            on dim_date.date = agg_instant_cycle.instant_eor_created_date
),

adoption_instant_cycle as (
    select
        cic.date,
        round(cic.cum_eor_entities_instant_cycle_created / ee.count_active_eor_entities, 4) as adoption_rate,
        cic.cum_eor_entities_instant_cycle_created as adoption_rate_numerator,
        ee.count_active_eor_entities as adoption_rate_denominator,
        'Instant EOR Offcycle' as feature_name,
        'EOR Entities Adopted Instant Offcycle' as adoption_metric_name,
        'PRMs' as feature_users,
        'GTM-60644' as gtm_epic,
        'GTM-75403' as gtm_data_task,
        0 as ops_hours_saved
    from cum_instant_cycle as cic
        left join active_eor_entities as ee
            on cic.date = ee.date
),


/* UNION ALL FEATURES
    Right now, table only have one feature.
    So the union all will be created with next feature data
    Union columns should be:
        - date from dim_date
        - adoption_rate
        - adoption_rate_numerator
        - adoption_rate_denominator
        - feature_name
        - adoption_metric_name
        - feature_users
        - gtm_epic
        - gtm_data_task
*/

union_all_features as (
    select *
    from adoption_feature_template
    union all
    select *
    from adoption_variance_explained
    union all
    select *
    from adoption_auto_explanation_monthly
    union all
    select *
    from adoption_eor_calendar
    union all
    select *
    from adoption_funding_request
    union all
    select *
    from adoption_manual_payout_package
    union all
    select *
    from adoption_updated_payout_package
    union all
    select *
    from adoption_data_change_report
    union all
    select *
    from cycles_no_gp_balancing_flag
    union all
    select *
    from cycles_no_eor_balancing_flag
    union all
    select *
    from adoption_orgin_submitted_csat
    union all
    select *
    from adoption_role_permission
    union all
    select *
    from adoption_multi_pgs
    union all
    select *
    from adoption_auto_approval_termination
    union all
    select *
    from third_party_mapping_final
    union all
    select *
    from adoption_pit_monday
    union all
    select *
    from adoption_self_service_payroll_activation
    union all
    select *
    from adoption_mass_edit_termination
    union all
    select *
    from adoption_parallel_run_comparison
    union all
    select *
    from adoption_parsing_engine
    union all
    select *
    from adoption_mass_import_contract_creation
    union all
    select *
    from adoption_self_serve_calendar_auto_approval_rate
    union all
    select *
    from adoption_instant_cycle
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['date', 'gtm_epic', 'adoption_metric_name']) }} as unique_key,

        -- Strings
        feature_name,
        adoption_metric_name,
        feature_users,
        gtm_epic,
        gtm_data_task,

        -- Numerics
        coalesce(adoption_rate, 0.0000) as adoption_rate,
        coalesce(adoption_rate_numerator, 0.00) as adoption_rate_numerator,
        coalesce(adoption_rate_denominator, 0.00) as adoption_rate_denominator,

        coalesce(ops_hours_saved, 0.00) as ops_hours_saved,

        -- Booleans
        date = last_day(date, 'week') as is_last_day_week,
        date = last_day(date, 'month') as is_last_day_month,
        date = last_day(date, 'quarter') as is_last_day_quarter,
        date = last_day(date, 'year') as is_last_day_year,

        -- Dates
        date

        -- Timestamps

    from union_all_features
)

select *
from final
