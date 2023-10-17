-- int_jira_deel__issues.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

{% set custom_field_id_list = ('assignee',  'customfield_13521',  'customfield_13518', 'customfield_13517', 'customfield_11196', 'customfield_11195', 'customfield_11145', 'customfield_11108', 'customfield_11192', 'customfield_11109', 'customfield_11193' , 'customfield_11194', 'customfield_10079', 'customfield_10316', 'customfield_10000', 'customfield_10893', 'customfield_10012', 'customfield_10931', 'customfield_10932', 'customfield_10892', 'customfield_10894', 'customfield_10895', 'customfield_10891', 'customfield_11181', 'customfield_10927', 'customfield_10808', 'customfield_10732', 'customfield_11154', 'customfield_10011', 'customfield_10014', 'customfield_11048', 'customfield_11049', 'customfield_10672', 'customfield_11136', 'customfield_11053', 'customfield_10010', 'customfield_10010', 'customfield_10010', 'customfield_10026', 'customfield_10080', 'customfield_10485', 'customfield_10172', 'customfield_10015', 'customfield_10393', 'customfield_10391', 'customfield_10390', 'customfield_10203', 'customfield_10412', 'customfield_10413', 'customfield_10411', 'customfield_10403', 'customfield_10405', 'customfield_10445', 'customfield_10446', 'customfield_10458', 'customfield_10439', 'customfield_10460', 'customfield_10461', 'customfield_10440', 'customfield_10443', 'customfield_10462', 'customfield_10466', 'customfield_10463', 'customfield_10441', 'customfield_10449', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10665', 'customfield_10705', 'customfield_10749', 'customfield_10706', 'customfield_10748', 'customfield_10747', 'customfield_10708', 'customfield_10714', 'customfield_10709', 'customfield_10712', 'customfield_10717', 'customfield_10707', 'customfield_10711', 'customfield_10716', 'customfield_10713', 'customfield_10715', 'customfield_10828', 'customfield_10411', 'customfield_10437', 'customfield_10136', 'customfield_10197', 'customfield_10416', 'customfield_10494', 'customfield_10808', 'customfield_10645', 'customfield_10010', 'customfield_10459', 'customfield_10685', 'customfield_10627', 'customfield_10702', 'customfield_10736', 'customfield_10910', 'customfield_10213', 'customfield_10745', 'customfield_11249', 'customfield_10384', 'customfield_10678', 'customfield_11253', 'customfield_10410', 'customfield_10310', 'customfield_10903', 'customfield_10835', 'customfield_10879', 'customfield_10938', 'customfield_10777', 'customfield_11226', 'customfield_12417', 'customfield_12384', 'customfield_10023',
                               'customfield_11025', 'customfield_10125', 'customfield_10288', 'customfield_10294', 'customfield_10289', 'customfield_10290', 'customfield_10291', 'customfield_10293', 'customfield_10295', 'customfield_10298', 'customfield_10299', 'customfield_10301', 'customfield_10297', 'customfield_10283', 'customfield_11356', 'customfield_10303', 'customfield_10304', 'customfield_10305', 'customfield_12408', 'customfield_12454','customfield_12452','customfield_12453', 'customfield_11225', 'customfield_12541', 'customfield_12520', 'customfield_12545', 'customfield_12479', 'customfield_12478', 'customfield_10204', 'customfield_10282', 'customfield_12436', 'customfield_12411', 'customfield_12443', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980', 'customfield_10675', 'customfield_10788', 'customfield_10787', 'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611', 'customfield_12655', 'customfield_12657', 'customfield_11088', 'customfield_10767', 'customfield_12692', 'customfield_12704', 'customfield_12705', 'customfield_12656', 'customfield_12721', 'customfield_12862', 'customfield_12722', 'customfield_12864', 'customfield_12730', 'customfield_12731', 'description', 'customfield_12726', 'customfield_12725', 'customfield_12727', 'customfield_12729', 'customfield_12732', 'customfield_12733', 'customfield_12734', 'customfield_12735', 'customfield_12737', 'customfield_12738', 'duedate', 'customfield_12894', 'customfield_12814', 'customfield_12817', 'customfield_12890', 'customfield_12918', 'customfield_12917', 'customfield_12921', 'customfield_12944', 'customfield_12942', 'customfield_12943', 'customfield_12948', 'customfield_12945', 'customfield_12915', 'customfield_12981', 'customfield_11210', 'customfield_10940', 'customfield_12469', 'customfield_10652', 'customfield_11055', 'customfield_11167', 'customfield_10167', 'customfield_11232', 'customfield_11233', 'customfield_12607', 'customfield_10667', 'customfield_10577', 'customfield_12773', 'customfield_11306', 'customfield_13678', 'customfield_13699', 'customfield_13167', 'customfield_12196', 'customfield_12837', 'customfield_12869', 'customfield_13706', 'customfield_13708', 'customfield_13753', 'customfield_13703', 'customfield_13710', 'customfield_13702', 'customfield_13701', 'customfield_13704', 'customfield_13709', 'customfield_13689', 'customfield_13777', 'customfield_10513', 'customfield_13780', 'customfield_10429', 'customfield_13819', 'customfield_13799',
                                'customfield_13923', 'customfield_13863', 'customfield_13864', 'customfield_13930', 'customfield_13929', 'customfield_13840', 'customfield_13844', 'customfield_13842', 'customfield_13868', 'customfield_13962', 'customfield_13869', 'customfield_13867', 'customfield_13870') %}

{% set oshd_subcategory_field_id_list = ('customfield_10463', 'customfield_10445', 'customfield_10446', 'customfield_10458', 'customfield_10439', 'customfield_10460', 'customfield_10461', 'customfield_10440', 'customfield_10443', 'customfield_10462', 'customfield_10466', 'customfield_10441', 'customfield_10449', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10665', 'customfield_10705') %}

{% set l2_and_l3_main_or_sub_category_field_id_list = ('customfield_10777', 'customfield_12443', 'customfield_10627', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980', 'customfield_10460', 'customfield_10461', 'customfield_10463', 'customfield_10675', 'customfield_10441', 'customfield_10788', 'customfield_10787', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611') %}


with issue_field_history as ( -- noqa: PRS
    select *
    from {{ ref('stg_jira_deel__issue_field_history') }} -- noqa: PRS
    where field_id in {{ custom_field_id_list }}
),

active_issue_field_history as (
    select
        *,
        iff(field_id in {{ oshd_subcategory_field_id_list }}, (rank() over (partition by issue_id order by issue_id, field_updated_at)), null) as oshd_subcategory_field_updated_order_asc,
        iff(field_id in {{ l2_and_l3_main_or_sub_category_field_id_list }}, (rank() over(partition by issue_id order by issue_id, field_updated_at)), null) as l2_and_l3_main_or_sub_category_field_updated_order_asc
    from issue_field_history
    where is_active = true
),

active_issue_multiselect_history as (
    select *
    from {{ ref('stg_jira_deel__issue_multiselect_history') }}
    where is_active = true
),

issue_multiselect_history as (
    select *
    from {{ ref('stg_jira_deel__issue_multiselect_history') }}
    where field_id in ('labels', 'customfield_10020')
),

int_jira_changelogs as (
    select
        *,
        iff(field_name = 'Status' and created_at != field_updated_at, rank() over (partition by issue_id, field_name order by  field_updated_at asc), null) as status_update_order_asc,
        iff(field_name = 'Status', rank() over (partition by issue_id, field_name order by field_updated_at desc), null) as status_update_order_desc
    from {{ ref('int_jira_deel__changelogs') }}
),

field_option as (
    select *
    from {{ ref('stg_jira_deel__field_option') }}
),

jira_user as (
    select *
    from {{ ref('stg_jira_deel__user') }}
),

jira_user_group as (
    select *
    from {{ ref('stg_jira_deel__user_group') }}
),

issue as (
    select *
    from {{ ref('stg_jira_deel__issue') }}
    where _fivetran_deleted = false
),

status as (
    select *
    from {{ ref('stg_jira_deel__status') }}
),

source_epic as (
    select e.*
    from {{ ref('stg_jira_deel__epic') }} as e
    left join issue as i
        on e.epic_issue_id = i.issue_id
    where i._fivetran_deleted = false
),

comment as (
    select
        id,
        issue_id,
        created,
        updated
    from {{ ref('stg_jira_deel__comment') }}
),

issue_link as (
    select *
    from {{ ref('stg_jira_deel__issue_link') }}
),

resolution as (
    select *
    from {{ ref('stg_jira_deel__resolution') }}
),

project as (
    select *
    from {{ ref('stg_jira_deel__project') }}
),

project_category as (
    select *
    from {{ ref('stg_jira_deel__project_category') }}
),

priority as (
    select *
    from {{ ref('stg_jira_deel__priority') }}
),

status_category as (
    select *
    from {{ ref('stg_jira_deel__status_category') }}
),

issue_type as (
    select *
    from {{ ref('stg_jira_deel__issue_type') }}
),

request as (
    select *
    from {{ ref('stg_jira_deel__request') }}
),

request_type as (
    select *
    from {{ ref('stg_jira_deel__request_type') }}
),

user_group_array as (
    select
        u.id as user_id,
        listagg(g.group_name, ', ') as user_groups
    from
        jira_user u
        left join jira_user_group g
            on u.id = g.user_id
    where g.group_name in ('Customer Support', 'product', 'Payroll Managers', 'Sales', 'Customer Success', 'Expansion Operations',
        'FinCrime Operations', 'Business Operation', 'People Team', 'Finance', 'FinTech & Platform Ops', 'Data & Analytics', 'Growth Team',
        'CX App & Automation Ops', 'Legal Operations', 'Core Ops', 'Global Mobility', 'Employee Experience', 'HR Experience', 'Revenue Operations',
        'Technical Operations', 'CS', 'salesss')
    group by 1
),

issues_preliminary as ( --preliminary issues join to use key fields in other CTEs before final join
    select
        ji.issue_id,
        ji.created_at,
        ji.due_date as due_date,
        ji.key as issue_key,
        ji.summary as issue_summary,
        ji.description as issue_description,
        ji.resolved as resolved_at,
        ji.parent_id,
        re.name as resolution,
        pr.key as project_key,
        pr.project_name,
        iff(pr.name in ('Home', 'Treasury'), 'Product', proy.name) as project_category,
        coalesce(prio.priority, 'No priority') as priority,
        coalesce(prio.priority_order, '5) No priority') as priority_order,
        sc.name as status_category,
        st.status_name,
        it.issue_type,
        u.user_name as assignee_name,
        u.email as assignee_email,
        u3.id as reporter_id,
        u2.user_name as lead_name,
        u3.user_name as reporter_name,
        u3.email as reporter_email,
        gr.group_name as user_group_dev,
        iff(gr3.group_name in ('Employee Experience', 'HR Experience'), true, false) as is_reporter_employee_experience,
        uga_rep.user_groups as reporter_groups,
        rt.name as form_name

    from -- noqa: PRS
        issue as ji
        left join resolution as re
            on re.id = ji.resolution
        left join project as pr
            on pr.id = ji.project
        left join project_category as proy
            on pr.project_category_id = proy.id
        left join priority as prio
            on prio.id = ji.priority
        left join status as st
            on st.id = ji.status
        left join status_category as sc
            on sc.id = st.status_category_id
        left join issue_type as it
            on it.id = ji.issue_type
        left join jira_user as u
            on u.id = ji.assignee
        left join jira_user as u2
            on u2.id = pr.lead_id
        left join jira_user as u3
            on u3.id = ji.reporter
        left join jira_user_group as gr
            on gr.user_id = u.id
            and lower(gr.group_name) = 'dev'
        left join jira_user_group as gr3
            on gr3.user_id = u3.id
            and gr3.group_name in ('Employee Experience', 'HR Experience')
        left join request as req
            on req.issue_id = ji.issue_id
        left join request_type as rt
            on rt.request_id = req.request_type_id
        left join user_group_array as uga_rep
            on uga_rep.user_id = ji.reporter
),

active_issue_field_history_fields as ( --retrieve all active_issue_field_history fields
    select
         ifh.issue_id,
         min(iff(ifh.field_id in {{ oshd_subcategory_field_id_list }}
                                and fo.field_option_name is not null and ifh.oshd_subcategory_field_updated_order_asc = 1, fo.field_option_name, null)) as oshd_subcategory,
         min(iff(ifh.field_id in ('customfield_10749', 'customfield_10706', 'customfield_10748', 'customfield_10747',
                                  'customfield_10708', 'customfield_10714', 'customfield_10709', 'customfield_10712',
                                  'customfield_10717', 'customfield_10707', 'customfield_10711', 'customfield_10716',
                                  'customfield_10713', 'customfield_10715', 'customfield_10828')
                                and fo.field_option_name is not null, fo.field_option_name, null)) as oshd_subcategory_2,
        min(iff(ifh.field_id in {{ l2_and_l3_main_or_sub_category_field_id_list }} and fo.field_option_name is not null
                                and ifh.l2_and_l3_main_or_sub_category_field_updated_order_asc = 1, fo.field_option_name, null)) as l2_and_l3_main_or_sub_category,
        min(iff(ifh.field_id = 'customfield_12417', fo.field_option_name, null)) as issue_domain,
         --go_to_market_project
         min(iff(ifh.field_id = 'customfield_10893', ifh.value, null))::date as current_release_date,
         min(iff(ifh.field_id = 'customfield_10012', fo.field_option_name, null)) as release_status,
         min(iff(ifh.field_id = 'customfield_10931', ifh.value, null)) as release_pm,
         min(iff(ifh.field_id = 'customfield_10932', ifh.value, null)) as product_ops,
         min(iff(ifh.field_id = 'customfield_10892', fo.field_option_name, null)) as release_tier,
         min(iff(ifh.field_id in ('customfield_10891', 'customfield_10877', 'customfield_11174'), fo.field_option_name, null)) as gtm_item,
         min(iff(ifh.field_id = 'customfield_11181', fo.field_option_name, null)) as financial_implications,
         min(iff(ifh.field_id = 'customfield_12607', fo.field_option_name, null)) as gtm_product_vertical,
         min(iff(ifh.field_id = 'customfield_13703', fo.field_option_name, null)) as gtm_product_sla_compliance,
         min(iff(ifh.field_id = 'customfield_13710', fo.field_option_name, null)) as gtm_product_governance_compliance,
         min(iff(ifh.field_id = 'customfield_13702', fo.field_option_name, null)) as gtm_product_governance_epic_delays,
         min(iff(ifh.field_id = 'customfield_13701', fo.field_option_name, null)) as gtm_product_governance_closed_tickets,
         min(iff(ifh.field_id = 'customfield_13704', fo.field_option_name, null)) as gtm_stakeholder_governance_closed_tickets,
         min(iff(ifh.field_id = 'customfield_13709', fo.field_option_name, null)) as gtm_successful_compliance,
         min(iff(ifh.field_id = 'customfield_13689', fo.field_option_name, null)) as gtm_stakeholder_ticket_type,
         min(iff(ifh.field_id = 'customfield_13777', fo.field_option_name, null)) as gtm_stakeholder_governance_team_level_compliance,
         min(iff(ifh.field_id = 'customfield_13799', ifh.value, null)) as gtm_product_team,
         min(iff(ifh.field_id = 'customfield_13863', fo.field_option_name, null)) as gtm_release_type,
         min(iff(ifh.field_id = 'customfield_13864', fo.field_option_name, null)) as gtm_rollout_plan,
         min(iff(ifh.field_id = 'customfield_13930', u3.user_name, null)) as gtm_product_director,
         min(iff(ifh.field_id = 'customfield_13929', u3.user_name, null)) as gtm_product_ops_manager,
         min(iff(ifh.field_id = 'customfield_13840', ifh.value, null)) as gtm_success_metric,
         min(iff(ifh.field_id = 'customfield_13844', ifh.value, null)) as gtm_looker_metric,
         min(iff(ifh.field_id = 'customfield_13842', fo.field_option_name, null)) as gtm_success_status,
         min(iff(ifh.field_id = 'customfield_13962', ifh.value, null)) as gtm_who_is_impacted_additional_details,
         min(iff(ifh.field_id = 'customfield_13869', ifh.value, null)) as gtm_who_is_not_impacted,
         min(iff(ifh.field_id = 'customfield_13867', ifh.value, null)) as gtm_rollout_plan_details,
         min(iff(ifh.field_id = 'customfield_13870', fo.field_option_name, null)) as gtm_confirm_if_any_implications_associated,
         --global_mobility_project
         min(iff(ifh.field_id = 'customfield_12520', ifh.value, null)) as gm_contract_id,
         min(iff(ifh.field_id = 'customfield_11145', fo.field_option_name, null)) as gm_country,
         min(iff(ifh.field_id = 'customfield_12545', fo.field_option_name, null)) as gm_internal_visa,
         min(iff(ifh.field_id = 'customfield_11108', ifh.value, null)) as gm_visa_issuance_date,
         min(iff(ifh.field_id = 'customfield_11109', ifh.value, null)) as gm_visa_expiration_date,
         min(iff(ifh.field_id = 'customfield_11192', ifh.value, null)) as gm_pa_fee_invoice_issued_date,
         min(iff(ifh.field_id = 'customfield_11193', ifh.value, null)) as gm_dep_fee_invoice_issued_date,
         min(iff(ifh.field_id = 'customfield_11194', ifh.value, null)) as gm_gov_fee_invoice_issued_date,
         min(iff(ifh.field_id = 'customfield_11195', ifh.value, null)) as gm_doc_fee_invoice_issued_date,
         min(iff(ifh.field_id = 'customfield_11196', ifh.value, null)) as gm_cancellation_fee_invoice_issued_date,
         min(iff(ifh.field_id = 'customfield_11232', fo.field_option_name, null)) as gm_request_type,
         min(iff(ifh.field_id = 'customfield_11233', fo.field_option_name, null)) as gm_request_subtype,
         min(iff(ifh.field_id = 'customfield_13517', fo.field_option_name, null)) as global_mobility_quarter,
         min(iff(ifh.field_id = 'customfield_13518', fo.field_option_name, null)) as global_mobility_work_type,
         min(iff(ifh.field_id = 'customfield_13521', fo.field_option_name, null)) as global_mobility_bug_type,
         --risk_reporting_project
         min(iff(ifh.field_id = 'customfield_10125', fo.field_option_name, null)) as rr_department,
         min(iff(ifh.field_id = 'customfield_10288', fo.field_option_name, null)) as rr_what_kind_of_op_risk,
         min(iff(ifh.field_id = 'customfield_10294', fo.field_option_name, null)) as rr_data_breach_has_occured,
         min(iff(ifh.field_id = 'customfield_10289', fo.field_option_name, null)) as rr_kind_of_third_party_risk,
         min(iff(ifh.field_id = 'customfield_10290', fo.field_option_name, null)) as rr_kind_of_tech_risk,
         min(iff(ifh.field_id = 'customfield_10291', fo.field_option_name, null)) as rr_kind_of_data_risk,
         min(iff(ifh.field_id = 'customfield_10293', fo.field_option_name, null)) as rr_kind_of_regulotaroy_risk,
         min(iff(ifh.field_id = 'customfield_10295', fo.field_option_name, null)) as rr_kind_of_data_breach,
         min(iff(ifh.field_id = 'customfield_10298', fo.field_option_name, null)) as rr_description_of_impact,
         min(iff(ifh.field_id = 'customfield_10299', fo.field_option_name, null)) as rr_usd_amount_financial_impact,
         min(iff(ifh.field_id = 'customfield_10301', fo.field_option_name, null)) as rr_number_of_users_affected,
         min(iff(ifh.field_id = 'customfield_10297', fo.field_option_name, null)) as rr_impact_type,
         min(iff(ifh.field_id = 'customfield_10283', fo.field_option_name, null)) as rr_risk_severity,
         min(iff(ifh.field_id = 'customfield_11356', fo.field_option_name, null)) as rr_risk_probability,
         min(iff(ifh.field_id = 'customfield_10303', fo.field_option_name, null)) as rr_actions_taken_to_remedy,
         min(iff(ifh.field_id = 'customfield_10304', fo.field_option_name, null)) as rr_describe_actions_taken,
         min(iff(ifh.field_id = 'customfield_10305', fo.field_option_name, null)) as rr_describe_planned_actions,
         min(iff(ifh.field_id = 'customfield_12408', fo.field_option_name, null)) as rr_final_risk_event_score,
         min(iff(ifh.field_id = 'customfield_10204', fo.field_option_name, null)) as rr_product_area,
         min(iff(ifh.field_id = 'customfield_10282', fo.field_option_name, null)) as rr_risk_type,
         min(iff(ifh.field_id = 'customfield_12436', fo.field_option_name, null)) as rr_mass_terminations,
         min(iff(ifh.field_id = 'customfield_12478', u3.user_name, null)) as rr_risk_owner_name,
         min(iff(ifh.field_id = 'customfield_12479', u3.user_name, null)) as rr_risk_manager_name,
         min(iff(ifh.field_id = 'customfield_12655', fo.field_option_name, null)) as rr_team,
         min(iff(ifh.field_id = 'customfield_11088', ifh.value, null)) as rr_slack_channel,
         min(iff(ifh.field_id = 'customfield_10767', ifh.value, null)) as rr_due_date,
         min(iff(ifh.field_id = 'customfield_13678', ifh.value, null)) as rr_number_of_due_date_extensions,
         --cxaa_project
         min(iff(ifh.field_id = 'customfield_12692', fo.field_option_name, null)) as cxaa_request_type,
         min(iff(ifh.field_id = 'customfield_12704', fo.field_option_name, null)) as cxaa_root_cause,
         min(iff(ifh.field_id = 'customfield_12705', fo.field_option_name, null)) as cxaa_root_cause_comment,
         --product_feedback_project
         min(iff(ifh.field_id = 'customfield_12721', ifh.value, null)) as pf_client,
         min(iff(ifh.field_id = 'customfield_12862', ifh.value, null)) as pf_client_admin_link,
         min(iff(ifh.field_id = 'customfield_12722', ifh.value, null)) as pf_client_tier,
         min(iff(ifh.field_id = 'customfield_12864', ifh.value, null)) as pf_client_arr,
         min(iff(ifh.field_id = 'customfield_12730', fo.field_option_name, null)) as pf_churn_risk_score,
         min(iff(ifh.field_id = 'customfield_12731', ifh.value, null)) as pf_churn_risk_justification,
         min(iff(ifh.field_id = 'description', ifh.value, null)) as pf_description,
         min(iff(ifh.field_id = 'customfield_12726', ifh.value, null)) as pf_desired_solution,
         min(iff(ifh.field_id = 'customfield_12725', fo.field_option_name, null)) as pf_csm_priority_score,
         min(iff(ifh.field_id = 'customfield_12727', ifh.value, null)) as pf_csm_priority_justification,
         min(iff(ifh.field_id = 'customfield_12732', fo.field_option_name, null)) as pf_product_vertical,
         min(iff(ifh.field_id = 'customfield_12733', fo.field_option_name, null)) as pf_business_unit,
         min(iff(ifh.field_id = 'customfield_12734', ifh.value, null)) as pf_feature_location,
         min(iff(ifh.field_id = 'customfield_12735', ifh.value, null)) as pf_possible_disadvantages,
         min(iff(ifh.field_id = 'customfield_12737', ifh.value, null)) as pf_jira_zd_link,
         min(iff(ifh.field_id = 'customfield_12738', ifh.value, null)) as pf_growth_opp,
         min(iff(ifh.field_id = 'duedate', ifh.value, null)) as pf_due_date,
         min(iff(ifh.field_id = 'customfield_12894', ifh.value, null)) as pf_timestamp,
         min(iff(ifh.field_id = 'customfield_12915', fo.field_option_name, null)) as pf_reporter_team,
         min(iff(ifh.field_id = 'customfield_12773', ifh.value, null)) as pf_product_team,
         --ops_feedback_project
         min(iff(ifh.field_id = 'customfield_12814', fo.field_option_name, null)) as opsf_business_unit,
         min(iff(ifh.field_id = 'customfield_12817', fo.field_option_name, null)) as opsf_churn_risk_score,
         min(iff(ifh.field_id = 'customfield_12890', fo.field_option_name, null)) as opsf_type_of_issue,
         min(iff(ifh.field_id = 'customfield_12918', u3.user_name, null)) as opsf_issue_manager,
         min(iff(ifh.field_id = 'customfield_12917', u3.user_name, null)) as opsf_issue_owner,
         min(iff(ifh.field_id = 'customfield_12921', fo.field_option_name, null)) as opsf_program,
         min(iff(ifh.field_id = 'customfield_12944', ifh.value, null)) as opsf_simplesat_id,
         min(iff(ifh.field_id = 'customfield_12942', fo.field_option_name, null)) as opsf_nps_issue_type,
         min(iff(ifh.field_id = 'customfield_12943', fo.field_option_name, null)) as opsf_nps_score,
         min(iff(ifh.field_id = 'customfield_12948', ifh.value, null)) as opsf_nps_status,
         min(iff(ifh.field_id = 'customfield_12945', ifh.value, null)) as opsf_nps_user_comment,
         min(iff(ifh.field_id = 'customfield_10577', ifh.value, null)) as opsf_client_name,
         min(iff(ifh.field_id = 'customfield_13699', fo.field_option_name, null)) as opsf_client_segment,
         min(iff(ifh.field_id = 'customfield_13167', ifh.value, null)) as opsf_issue_category,
         min(iff(ifh.field_id = 'customfield_12196', ifh.value, null)) as opsf_arr,
         min(iff(ifh.field_id = 'customfield_12837', ifh.value, null)) as opsf_org_id,
         min(iff(ifh.field_id = 'customfield_12869', ifh.value, null)) as opsf_admin_org_link,
         min(iff(ifh.field_id = 'customfield_13706', u3.user_name, null)) as opsf_account_owner_manager,
         min(iff(ifh.field_id = 'customfield_13708', ifh.value, null)) as opsf_vitally_note_link,
         min(iff(ifh.field_id = 'customfield_13753', fo.field_option_name, null)) as opsf_escalation_outcome,
         min(iff(ifh.field_id = 'customfield_10513', u3.user_name, null)) as opsf_employee_full_name,
         --payroll_service_desk
         min(iff(ifh.field_id = 'customfield_11210', fo.field_option_name, null)) as psd_payroll_root_cause,
         min(iff(ifh.field_id = 'customfield_10940', fo.field_option_name, null)) as psd_initial_ticket_quality,
         min(iff(ifh.field_id = 'customfield_10938', fo.field_option_name, null)) as payroll_product_area,
         min(iff(ifh.field_id = 'customfield_11225', fo.field_option_name, null)) as global_payroll_area,
         min(iff(ifh.field_id = 'customfield_10777', fo.field_option_name, null)) as main_category_global_payroll,
         min(iff(ifh.field_id = 'customfield_11226', fo.field_option_name, null)) as does_the_fix_require_deployment,
         min(iff(ifh.field_id = 'customfield_10310', fo.field_option_name, null)) as payroll_month,
         min(iff(ifh.field_id = 'customfield_10903', fo.field_option_name, null)) as payroll_year,
         --other_projects
         min(iff(ifh.field_id = 'customfield_10079', fo.field_option_name, null)) as bug_discovered_on, --name bug_discovery as bd
         min(iff(ifh.field_id = 'customfield_12411', fo.field_option_name, null)) as manual_redlines_ea_change_required, --manual_redlines_ea_change_required as mrecr
         min(iff(ifh.field_id = 'customfield_10316', fo.field_option_name, null)) as assigned_region_legal, --ticket_legal_region
         min(iff(ifh.field_id = 'customfield_10808', fo.field_option_name, null)) as all_countries,
         min(iff(ifh.field_id = 'customfield_10732', fo.field_option_name, null)) as is_customer_request,
         min(iff(ifh.field_id = 'customfield_11154', fo.field_option_name, null)) as ea_redlines,
         min(iff(ifh.field_id = 'customfield_10000' and ifh.value != '{}', 1, null)) as has_code_changes,
         min(iff(ifh.field_id = 'customfield_11048', fo.field_option_name, null)) as oshd_tier,
         min(iff(ifh.field_id = 'customfield_11049', fo.field_option_name, null)) as product_team_owning_oshd_issue,
         min(iff(ifh.field_id = 'customfield_10672', ifh.value, null)) as oshd_cause,
         min(iff(ifh.field_id = 'customfield_11136', ifh.value, null)) as oshd_issue_sub_category,
         min(iff(ifh.field_id = 'customfield_11053', ifh.value, null)) as oshd_notes,
         min(iff(ifh.field_id = 'customfield_12657', fo.field_option_name, null)) as sop_team,
         min(iff(ifh.field_id = 'customfield_12656', fo.field_option_name, null)) as sop_escalate_to,
         min(iff(ifh.field_id = 'customfield_12469', fo.field_option_name, null)) as is_this_for_eor_or_gp,
         min(iff(ifh.field_id = 'customfield_10485', fo.field_option_name, null)) as oshd_team_handling,
         min(iff(ifh.field_id = 'customfield_10172', ifh.value, null)) as client_name_requester, --cnr.value as client_name_requester,
         min(iff(ifh.field_id = 'customfield_10015', ifh.value, null)) as ticket_start_date,
         min(iff(ifh.field_id = 'customfield_10393', ifh.value, null)) as impact_field,
         min(iff(ifh.field_id = 'customfield_10391', ifh.value, null)) as target_kpi,
         min(iff(ifh.field_id = 'customfield_10390', fo.field_option_name, null)) as ticket_size,
         min(iff(ifh.field_id in ('customfield_10203', 'customfield_10412'), fo.field_option_name, null)) as legal_request_type, --legal_request_type
         min(iff(ifh.field_id = 'customfield_10413', fo.field_option_name, null)) as incorrectly_requested, --incorrectly_requested
         min(iff(ifh.field_id = 'customfield_10411', fo.field_option_name, null)) as corresponding_type_of_this_request, --corresponding_type_of_this_request
         min(iff(ifh.field_id = 'customfield_10411' and fo.field_option_name not in ('Common', 'Gap', 'Complex', 'Incorrectly Requested'), fo.field_option_name, null)) as oshd_gap_type, --oshd_gap_type --Exclude previous categories that were replaced
         min(iff(ifh.field_id = 'customfield_10437' and fo.field_option_name = 'Bug', true, null)) as oshd_is_bug, --oshd_is_bug
         min(iff(ifh.field_id = 'customfield_10416', fo.field_option_name, null)) as team_owning_the_request,
         min(iff(ifh.field_id = 'customfield_10645', ifh.value, null)) as admin_link_to_the_profile,
         min(iff(ifh.field_id = 'customfield_10645', split_part(split_part(ifh.value, 'users/',2),'/',1), null)) as vitally_id,
         min(iff(ifh.field_id = 'customfield_10010', ifh.value, null)) as oshd_request_type2, --oshd_request_type2
         min(iff(ifh.field_id = 'customfield_10685', substring(fo.field_option_name,-3,3), null)) as withdrawal_currency,
         min(iff(ifh.field_id = 'customfield_10627', fo.field_option_name, null)) as eor_main_category,
         min(iff(ifh.field_id = 'customfield_10702', fo.field_option_name, null)) as what_is_lacking_escalation_reason,
         min(iff(ifh.field_id = 'customfield_10702', u.user_name, null)) as what_is_lacking_author_name,
         min(iff(ifh.field_id = 'customfield_10736', fo.field_option_name, null)) as what_type_of_access_is_required,
         min(iff(ifh.field_id = 'customfield_10736', u.user_name, null)) as what_type_of_access_is_required_author_name,
         min(iff(ifh.field_id = 'customfield_10910', fo.field_option_name, null)) as reasons_for_handover,
         min(iff(ifh.field_id = 'customfield_10910', u.user_name, null)) as reasons_for_handover_author_name,
         min(iff(ifh.field_id = 'customfield_10213', ifh.value, null)) as contractor_name,
         min(iff(ifh.field_id = 'customfield_10745', ifh.value, null)) as amount_to_be_refunded,
         min(iff(ifh.field_id = 'customfield_11249', ifh.value, null)) as organization_id,
         min(iff(ifh.field_id = 'customfield_10384', ifh.value, null)) as contract_oid,
         min(iff(ifh.field_id = 'customfield_10678', ifh.value, null)) as admin_contract_link,
         min(iff(ifh.field_id = 'customfield_11253', fo.field_option_name, null)) as customer_tier,
         min(iff(ifh.field_id = 'customfield_10410', fo.field_option_name, null)) as product_line_assignment, --product_line_assignment
         min(iff(ifh.field_id = 'customfield_10835', fo.field_option_name, null)) as was_this_false_alarm,
         min(iff(ifh.field_id = 'customfield_12384', fo.field_option_name, null)) as components_health,
         min(iff(ifh.field_id = 'customfield_12452', fo.field_option_name, null)) as des_figma_status,
         min(iff(ifh.field_id = 'customfield_12453', fo.field_option_name, null)) as des_deel_ui_status,
         min(iff(ifh.field_id = 'customfield_12454', fo.field_option_name, null)) as des_documentation_status,
         min(iff(ifh.field_id = 'customfield_11145', fo.field_option_name, null)) as escalation_onhold_on_other_team,
         min(iff(ifh.field_id = 'customfield_11025', fo.field_option_name, null)) as onhold_on_other_team,
         min(iff(ifh.field_id = 'customfield_10026', ifh.value, null)) as story_points, -- changed join order tbc
         min(iff(ifh.field_id = 'customfield_10080', fo.field_option_name, null)) as issue_category, -- changed join order tbc
         min(iff(ifh.field_id = 'customfield_10136' and ifh.value ilike '%@%' and trim(ifh.value) not like '% %', trim(lower(ifh.value)), null)) as contractor_email1,
         min(iff(ifh.field_id = 'customfield_10197' and ifh.value ilike '%@%' and trim(ifh.value) not like '% %', trim(lower(ifh.value)), null)) as contractor_email2,
         max(case
                 when ifh.field_id = 'customfield_10459' and fo.field_option_name ilike '%jpm%' then 'jpmorgan'
                 when ifh.field_id = 'customfield_10459' and fo.field_option_name = 'Bank Transfer (SWIFT / Local Bank)' then 'bts'
                 when ifh.field_id = 'customfield_10459' and fo.field_option_name not ilike '%jpm%' and fo.field_option_name != 'Bank Transfer (SWIFT / Local Bank)' then lower(fo.field_option_name)
             end) as withdrawal_provider,
         min(iff(ifh.field_id = 'customfield_10879', u2.name, null)) as zd_escalator,
         min(iff(ifh.field_id = 'customfield_10879', u2.support_team_lead, null)) as zd_escalator_team,
         min(iff(ifh.field_id = 'customfield_10879', u2.pod_affiliation, null)) as zd_escalator_pod,
         min(iff(ifh.field_id = 'customfield_10879', u2.user_age, null)) as zd_escalator_age,
         min(iff(ifh.field_id = 'customfield_10023', ifh.value, null)) as sla_target_end,
         min(iff(ifh.field_id in ('customfield_10011', 'customfield_10014'), ifh.value, null)) as epic_value,
         min(iff(ifh.field_id in ('customfield_10652', 'customfield_11055'), fo.field_option_name, null)) as fincrime_type_of_review_requested,
         min(iff(ifh.field_id = 'customfield_11167', fo.field_option_name, null)) as fincrime_type_of_fraud_incident,
         min(iff(ifh.field_id in ('customfield_10403', 'customfield_10405') and fo.field_option_name is not null, fo.field_option_name, null)) as decline_reason,
         min(iff(ifh.field_id in ('customfield_10494', 'customfield_10808') and fo.field_option_name is not null, fo.field_option_name, null)) as employment_country,
         min(iff(ifh.field_id = 'customfield_10667', fo.field_option_name, null)) as fincrime_accounts_count,
         min(iff(ifh.field_id = 'customfield_10167', ifh.value, null)) as oshd_country,
         min(iff(ifh.field_id = 'customfield_11306', fo.field_option_name, null)) as customer_size,
         min(iff(ifh.field_id = 'customfield_13780', fo.field_option_name, null)) as ec_team,
         min(iff(ifh.field_id = 'customfield_10429', fo.field_option_name, null)) as is_oshd_request_related_to_zd_ticket,
         min(iff(ifh.field_id = 'customfield_13819', fo.field_option_name, null)) as is_oshd_related_to_gp_onboarding_hris,
         min(iff(ifh.field_id = 'customfield_13923', fo.field_option_name, null)) as oshd_select_type_of_ticket


    from
        active_issue_field_history as ifh
        left join field_option as fo
               on fo.id::string = ifh.value::string
        left join jira_user as u
               on ifh.author_id = u.id
        left join jira_user as u3
               on ifh.value = u3.id
        left join {{ ref('stg_zendesk_support_deel__users') }} as u2
               on u2.user_id::string = ifh.value::string
    where ifh.field_id in ('customfield_10460', 'customfield_10461', 'customfield_10440', 'customfield_10443', 'customfield_10462', 'customfield_10466', 'customfield_10441', 'customfield_10449', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10665', 'customfield_10705', ---OSHD_SubCategory
                        'customfield_10749', 'customfield_10706', 'customfield_10748', 'customfield_10747', 'customfield_10708', 'customfield_10714', 'customfield_10709', 'customfield_10712', 'customfield_10717', 'customfield_10707', 'customfield_10711', 'customfield_10716', 'customfield_10713', 'customfield_10715', 'customfield_10828', ---OSHD_SubCategory2
                        'customfield_10777', 'customfield_12443', 'customfield_10627', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980', 'customfield_10460', 'customfield_10461', 'customfield_10463', 'customfield_10675', 'customfield_10441', 'customfield_10788', 'customfield_10787', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611', -- SOP_escalation_category
                        'customfield_10893', 'customfield_10012', 'customfield_10931', 'customfield_10932', 'customfield_10892', 'customfield_10891', 'customfield_11181', 'customfield_12607', 'customfield_13703', 'customfield_13710', 'customfield_13702', 'customfield_13701', 'customfield_13704', 'customfield_13709', 'customfield_13689', 'customfield_13777', 'customfield_10877', 'customfield_11174', 'customfield_13799', 'customfield_13863', 'customfield_13864', 'customfield_13930', 'customfield_13929', 'customfield_13840', 'customfield_13844', 'customfield_13842', 'customfield_13962', 'customfield_13869', 'customfield_13867',  'customfield_13870',--go_to_market_project
                        'customfield_13521',  'customfield_13518', 'customfield_13517', 'customfield_12520', 'customfield_11145', 'customfield_12545', 'customfield_11108', 'customfield_11109', 'customfield_11192', 'customfield_11193', 'customfield_11194', 'customfield_11195', 'customfield_11196', 'customfield_11232', 'customfield_11233', --global_mobility_project
                        'customfield_10125', 'customfield_10288', 'customfield_10294', 'customfield_10289', 'customfield_10290', 'customfield_10291', 'customfield_10293', 'customfield_10295', 'customfield_10298', 'customfield_10299', 'customfield_10301', 'customfield_10297', 'customfield_10283', 'customfield_11356', 'customfield_10303', 'customfield_10304', 'customfield_10305', 'customfield_12408', 'customfield_10204', 'customfield_10282', 'customfield_12436', 'customfield_12478', 'customfield_12479', 'customfield_12655', 'customfield_11088', 'customfield_10767', 'customfield_13678',--risk_reporting_project
                        'customfield_12692', 'customfield_12704', 'customfield_12705', --cxaa_project
                        'customfield_12721', 'customfield_12862', 'customfield_12722', 'customfield_12864', 'customfield_12730', 'customfield_12731', 'description', 'customfield_12726', 'customfield_12725', 'customfield_12727', 'customfield_12729', 'customfield_12732', 'customfield_12733', 'customfield_12734', 'customfield_12735', 'customfield_12737', 'customfield_12738', 'duedate', 'customfield_12894', 'customfield_12915', 'customfield_12773', --product_feedback_project
                        'customfield_12814', 'customfield_12817', 'customfield_12890', 'customfield_12918', 'customfield_12917', 'customfield_12921', 'customfield_12944', 'customfield_12942', 'customfield_12943', 'customfield_12948', 'customfield_12945', 'customfield_10577', 'customfield_13699', 'customfield_13167', 'customfield_12196', 'customfield_12837', 'customfield_12869', 'customfield_13706', 'customfield_13708', 'customfield_13753', 'customfield_10513',--ops_feedback_project
                        'customfield_11210', 'customfield_10940', 'customfield_10938', 'customfield_11225', 'customfield_10777', 'customfield_11226', 'customfield_10310', 'customfield_10903',--payroll_service_desk
                        'customfield_10079', 'customfield_12411', 'customfield_10316', 'customfield_10808', 'customfield_10732', 'customfield_11154', 'customfield_10000', 'customfield_11048', 'customfield_11049', 'customfield_10672', 'customfield_11136', 'customfield_11053', 'customfield_12657', 'customfield_12656', 'customfield_12469', 'customfield_10485', 'customfield_10172', 'customfield_10015', 'customfield_10393', 'customfield_10391', 'customfield_10390', 'customfield_10413', 'customfield_10411', 'customfield_10437', 'customfield_10416', 'customfield_12417', 'customfield_10203', 'customfield_10412', 'customfield_10910', 'customfield_10167',
                        'customfield_10645', 'customfield_10010', 'customfield_10685', 'customfield_10627', 'customfield_10702', 'customfield_10736', 'customfield_10213', 'customfield_10745', 'customfield_11249', 'customfield_10384', 'customfield_10678', 'customfield_11253', 'customfield_10410', 'customfield_10835', 'customfield_12384', 'customfield_12452', 'customfield_12453', 'customfield_12454', 'customfield_11145', 'customfield_11025', 'customfield_10026', 'customfield_10080', 'customfield_10136', 'customfield_10197', 'customfield_10459', 'customfield_10879', 'customfield_10023', 'customfield_11181', 'customfield_10011', 'customfield_10014', 'customfield_10652', 'customfield_11055', 'customfield_11167',
                        'customfield_10463', 'customfield_10445', 'customfield_10446', 'customfield_10458', 'customfield_10439', 'customfield_10403', 'customfield_10405', 'customfield_10494', 'customfield_10808', 'customfield_10667', 'customfield_11306', 'customfield_13780', 'customfield_10429', 'customfield_13819', 'customfield_13923'
     )
    and ifh.value is not null
group by 1
),

active_issue_multiselect_history_fields as ( --retrieve all active_issue_multiselect_history fields
    select
        mh.issue_id,
        --go_to_market_project2
        array_agg(iff(mh.field_id = 'customfield_10895', fo.field_option_name, null)) as release_type,
        array_agg(iff(mh.field_id = 'customfield_10927', fo.field_option_name, null)) as stakeholders,
        listagg(iff(mh.field_id = 'customfield_13878', fo.field_option_name, null), ', ') as flag_if_any_of_the_following_apply_to_your_release,
        listagg(iff(mh.field_id = 'customfield_13868', fo.field_option_name, null), ', ') as gtm_who_is_impacted,
        --global_mobility_project
        array_agg(iff(mh.field_id = 'customfield_12981', fo.field_option_name, null)) as gm_visa_type_array,
        --risk_reporting_project
        --cxaa_project
        --product_feedback_project
        min(iff(mh.field_id = 'customfield_12729', mh.value, null)) as pf_product_category,
        --ops_feedback_project
        --payroll_service_desk
        array_to_string(array_agg(iff(mh.field_id = 'customfield_12981', fo.field_option_name, null)), ', ') as psd_quality_label_reason
        --other_projects

    from
        active_issue_multiselect_history as mh
        left join field_option as fo
            on fo.id::string = mh.value::string
    where mh.field_id in ('customfield_10895', 'customfield_10927', 'customfield_13878', 'customfield_13868',--go_to_market_project2
                        'customfield_12541',--global_mobility_project
                        'customfield_12729', --product_feedback_project
                        'customfield_12981'--payroll_service_desk
                        )
    group by 1
),

issue_field_history_fields as ( --retrieve all issue_field_history fields
    select
        ifh.issue_id,
        min(iff(ifh.field_id = 'assignee', ifh.field_updated_at, null)) as first_assigned_at,
        min(iff(ifh.field_id = 'customfield_11025' and fo.field_option_name = '3rd Party', true, null)) as was_ever_onhold_on_3rd_party

    from
        issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where ifh.field_id in ('assignee', 'customfield_11025')
        and ifh.value is not null
    group by 1
),

int_jira_changelogs_fields as (--retrieve all int_jira_changelogs fields
    select
         ijc.issue_id,
         min(iff(ijc.field_name = 'Status' and ijc.status_update_order_asc = 2, ijc.field_updated_at , null)) as first_status_update_at,
         min(iff(ijc.field_name = 'Status' and ijc.status_update_order_asc = 2, ijc.status_update , null)) as first_status_update,
         min(iff(ijc.field_name = 'Status' and ijc.status_update_order_asc = 2, ijc.user_name , null)) as first_status_updated_by_user,
         min(iff(ijc.field_name = 'Status' and ijc.status_update_order_desc = 1, ijc.user_name , null)) as last_status_updated_by_user,
         min(iff(ijc.field_name = 'Status' and lower(ijc.status_update) != 'to do', ijc.field_updated_at, null)) as custom_mobility_status_start_at,
         max(iff(ijc.status_update in ('Done', 'Closed', 'Released', 'Resolved'), ijc.field_updated_at, null)) as custom_mobility_status_done_at,
         min(iff(ijc.field_name = 'Escalated to' and ijc.update_is_active = 'TRUE' and ijc.field_option_name is not null, ijc.field_option_name , null)) as escalated_to,
         min(iff(ijc.field_name = 'High Value' and ijc.field_option_name is not null, ijc.field_option_name , null)) as high_value,
         min(iff(ijc.field_name = 'Main-category - Payments' and ijc.update_is_active = 'TRUE' and ijc.field_option_name is not null, ijc.field_option_name, null)) as main_category__payments,
         min(iff(ijc.field_name = 'Team Handling' and ijc.update_is_active = 'TRUE' and ijc.field_option_name is not null, ijc.field_option_name, null)) as team_handling,
         min(iff(ijc.field_name = 'Team  Handling' and ijc.update_is_active = 'TRUE' and ijc.field_option_name is not null, ijc.field_option_name, null)) as team__handling,
         min(iff(ijc.field_name = 'Team Handling' and ijc.update_is_active = 'TRUE' and ijc.field_option_name is not null, ijc.field_option_name, null)) as team_handling_last_update_at,
         min(iff(ijc.field_name = 'Team  Handling' and ijc.update_is_active = 'TRUE' and ijc.field_option_name is not null, ijc.field_option_name, null)) as team__handling_last_update_at,
         count(distinct iff(ijc.field_name = 'Assignee' and ijc.field_value_updated is not null, ijc.field_value_updated, null)) as number_of_assignees,
         min(iff(ijc.field_name = 'Status' and ijc.status_update = 'Escalated', ijc.status_update, null)) as escalated_status_update,
         min(iff(ijc.field_name = 'Status' and ijc.status_update = 'Escalated', ijc.field_updated_at, null)) as escalated_status_update_at,
         max(ijc.field_updated_at) as last_field_update_date,
         max(iff(ijc.field_name = 'Status' and ijc.status_update ilike 'reopened', ijc.field_updated_at, null)) as last_reopening,
         sum(iff(ijc.field_name = 'Status' and ijc.status_update ilike 'reopened', 1, null)) as times_reopened,
         min(iff(ijc.status_update = 'Enquiry', true, null)) as was_ever_on_3rd_party_enquiry_status,
         min(iff(ijc.field_name = 'Release date GTM', ijc.field_value_updated, null))::date as first_release_date

    from
     int_jira_changelogs as ijc
    group by 1
),

linked_issues_fields as (--retrieve all issue_link fields
    select
        il.issue_id,
        min(aifhf.financial_implications) as caused_by_issue_financial_implications,
        array_agg(iff(il.relationship = 'is caused by', il.related_issue_id, null)) as caused_by_issue_ids,
        array_agg(iff(il.relationship = 'is caused by', ji2.issue_key, null)) as caused_by_issue_keys,
        array_agg(iff(il.relationship = 'is caused by', ji2.status_name, null)) as caused_by_issue_statuses,
        count(iff(ji2.project_key = 'HOESD', 1, null)) as count_linked_hoesd_issues,
        count_linked_hoesd_issues > 0 as has_linked_hoesd_issues

    from
        issue_link as il
        left join active_issue_field_history_fields as aifhf
            on aifhf.issue_id = il.related_issue_id
        left join issues_preliminary as ji2
            on ji2.issue_id = il.related_issue_id
    group by 1
),

parent_child_issues_fields as (--retrieve all aggregations by parent_id
    select
        ji.parent_id,
        count(ji.issue_id) as ct_child_issues,
        count(case when ji.status_name in ('Closed', 'Ready to Deploy', 'Done') then ji.issue_id end) as ct_closed_child_issues,
        min(ijcf.custom_mobility_status_start_at) as epic_child_earliest_start_date,
        max(ijcf.custom_mobility_status_done_at) as epic_child_Latest_end_date

    from
        issues_preliminary as ji
        left join int_jira_changelogs_fields as ijcf
            on ji.issue_id = ijcf.issue_id
    group by 1
),

epics_fields as (--retrieve all Epics info by epic_key/child&parent
    select
        ji0.issue_id as epic_issue_id,
        ep.epic_name,
        ep.epic_key,
        try_cast(aifhf.epic_value as integer) as epic_value,
        ep1.epic_issue_id as epic_value_issue_id,
        ep1.epic_key as epic_value_key,
        ep1.epic_name as epic_value_name,
        ji4.issue_id as epic_issue_id2,
        ji4.key as epic_key2,
        coalesce(ji.issue_id, ji2.issue_id, ji3.issue_id, ji4.issue_id) as top_epic_issue_id,
        coalesce(ji.key, ji2.key, ji3.key, ji4.key) as top_epic_key,
        ji4.summary as epic_parent_id_summary,
        ep2.name as epic_parent1_epic_name,
        ijc.high_value

    from
        issue as ji0
        left join source_epic as ep
            on ep.epic_key = ji0.key
        left join active_issue_field_history_fields as aifhf
            on aifhf.issue_id = ji0.issue_id
        left join source_epic as ep1
            on aifhf.epic_value::string = ep1.epic_issue_id::string
        left join issue as ji4
            on ji0.parent_id = ji4.issue_id
            and ji0.parent_id is not null
        left join issue as ji3
            on ji4.parent_id = ji3.issue_id
            and ji4.parent_id is not null
        left join issue as ji2
            on ji3.parent_id = ji2.issue_id
            and ji3.parent_id is not null
        left join issue as ji
            on ji2.parent_id = ji.issue_id
            and ji2.parent_id is not null
        left join source_epic as ep2
            on ep2.epic_key = coalesce(ji.key, ji2.key, ji3.key, ji4.key)
        left join int_jira_changelogs_fields as ijc
            on ijc.issue_id = coalesce(try_cast(aifhf.epic_value as integer), ji4.issue_id, ep1.epic_issue_id)
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14
),

last_comment as (--retrieve Comments aggregated info
    select
        co.issue_id,
        max(co.updated) as last_comment_date
    from comment as co
    group by 1
),

sla_starting_timer as (--retrieve SLA info
    select
        ji.issue_id,
        coalesce(rs.last_reopening, ji.created_at) as sla_starting_timer,
        iff(datediff('day',coalesce(rs.last_reopening, ji.created_at),current_date()) > 30, ' 30 days +', to_char(coalesce(rs.last_reopening, ji.created_at),'yyyy-mm-dd')) as sla_starting_timer_category
    from
        issues_preliminary as ji
        left join int_jira_changelogs_fields as rs
            on ji.issue_id = rs.issue_id
),

first_response_time as (--retrieve aggregated custom FRT/comments after SLA was triggered
    select
        ji.issue_id,
        ji.sla_starting_timer,
        min(co.created) as first_response_time,
        count(co.id) as number_of_comments
    from
        sla_starting_timer as ji
        left join comment as co
            on co.issue_id = ji.issue_id
    where
        ji.sla_starting_timer < co.created
    group by 1,2
),

active_labels_array as (--retrieve aggregated Labels
    select
        multi2.issue_id,
        array_agg(multi2.value) as labels_array
    from
        active_issue_multiselect_history as multi2
    where multi2.field_id = 'labels'
    group by 1
),

multiselect_events_inserted_at as (--retrieve sla breached time using Labels timestamp
    select
        multi2.issue_id,
        min(iff(multi2.value = 'TPT_Breached', time, null)) as tpt_breached_at,
        min(iff(multi2.value = 'Pending_Requestor_Breached', time, null)) as pending_requestor_breached_at,
        min(iff(multi2.value = 'l3-sla-breached', time, null)) as l3_breached_at,
        min(iff(multi2.field_id = 'customfield_10020' and multi2.value is not null, multi2.time, null)) as first_sprint_added_time

    from
        issue_multiselect_history as multi2
    group by 1
),

final as ( -- final to combine all CTEs
    select
        ilsp.issue_id,
        ilsp.created_at,
        ilsp.issue_key,
        ilsp.issue_summary,
        ilsp.issue_description,
        ilsp.resolution,
        ilsp.resolved_at,
        ilsp.due_date,
        ilsp.project_key,
        ilsp.project_name,
        ilsp.project_category,
        ilsp.assignee_name,
        ilsp.assignee_email,
        ilsp.lead_name,
        ilsp.reporter_id,
        ilsp.reporter_name,
        ilsp.reporter_email,
        ilsp.user_group_dev,
        ilsp.priority,
        ilsp.priority_order,
        ilsp.status_category,
        ilsp.status_name,
        ilsp.issue_type,
        ilsp.reporter_groups,
        ilsp.form_name,
        ilsp.is_reporter_employee_experience,
        iff(datediff('day',ilsp.created_at,current_date()) > 30, ' 30 days +', to_char(ilsp.created_at,'yyyy-mm-dd')) as created_date_category,
        iff(ilsp.resolved_at is null, timestampdiff(day, ilsp.created_at, current_date()), null) as days_open,
        datediff('hours', ilsp.created_at, ilsp.resolved_at) as hours_to_resolution,

        ---OSHD_subcategory & SOP fields
        aifhf.oshd_subcategory,
        aifhf.oshd_subcategory_2,
        aifhf.issue_domain,
        aifhf.l2_and_l3_main_or_sub_category,
        ---go_to_market_project
        ijcf.first_release_date,
        aifhf.current_release_date,
        aifhf.release_status,
        aifhf.release_pm,
        aifhf.product_ops,
        aifhf.release_tier,
        aifhf.gtm_item,
        aifhf.financial_implications,
        aifhf.gtm_product_vertical,
        iff(aimfhf.release_type = [], null, aimfhf.release_type) as release_type,
        iff(aimfhf.stakeholders = [], null, aimfhf.stakeholders) as stakeholders,
        iff(aimfhf.flag_if_any_of_the_following_apply_to_your_release = '', null, aimfhf.flag_if_any_of_the_following_apply_to_your_release) as flag_if_any_of_the_following_apply_to_your_release,
        iff(aimfhf.gtm_who_is_impacted = '', null, aimfhf.gtm_who_is_impacted) as gtm_who_is_impacted,
        aifhf.gtm_product_sla_compliance,
        aifhf.gtm_product_governance_compliance,
        aifhf.gtm_product_governance_epic_delays,
        aifhf.gtm_product_governance_closed_tickets,
        aifhf.gtm_stakeholder_governance_closed_tickets,
        aifhf.gtm_successful_compliance,
        aifhf.gtm_stakeholder_ticket_type,
        aifhf.gtm_stakeholder_governance_team_level_compliance,
        aifhf.gtm_product_team,
        aifhf.gtm_release_type,
        aifhf.gtm_rollout_plan,
        aifhf.gtm_product_director,
        aifhf.gtm_product_ops_manager,
        aifhf.gtm_success_metric,
        aifhf.gtm_looker_metric,
        aifhf.gtm_success_status,
        aifhf.gtm_who_is_impacted_additional_details,
        aifhf.gtm_who_is_not_impacted,
        aifhf.gtm_rollout_plan_details,
        aifhf.gtm_confirm_if_any_implications_associated,

        --global_mobility_project
        aifhf.gm_contract_id,
        aifhf.gm_country,
        aifhf.gm_internal_visa,
        aifhf.gm_visa_issuance_date,
        aifhf.gm_visa_expiration_date,
        aifhf.gm_pa_fee_invoice_issued_date,
        aifhf.gm_dep_fee_invoice_issued_date,
        aifhf.gm_doc_fee_invoice_issued_date,
        aifhf.gm_cancellation_fee_invoice_issued_date,
        aimfhf.gm_visa_type_array,
        aifhf.gm_request_type,
        aifhf.gm_request_subtype,
        aifhf.global_mobility_quarter,
        aifhf.global_mobility_work_type,
        aifhf.global_mobility_bug_type,

        --risk_reporting_project
        aifhf.rr_department,
        aifhf.rr_what_kind_of_op_risk,
        aifhf.rr_data_breach_has_occured,
        aifhf.rr_kind_of_third_party_risk,
        aifhf.rr_kind_of_tech_risk,
        aifhf.rr_kind_of_data_risk,
        aifhf.rr_kind_of_regulotaroy_risk,
        aifhf.rr_kind_of_data_breach,
        aifhf.rr_description_of_impact,
        aifhf.rr_usd_amount_financial_impact,
        aifhf.rr_number_of_users_affected,
        aifhf.rr_impact_type,
        aifhf.rr_risk_severity,
        aifhf.rr_risk_probability,
        aifhf.rr_actions_taken_to_remedy,
        aifhf.rr_describe_actions_taken,
        aifhf.rr_describe_planned_actions,
        aifhf.rr_final_risk_event_score,
        aifhf.rr_risk_manager_name,
        aifhf.rr_risk_owner_name,
        aifhf.rr_mass_terminations,
        aifhf.rr_risk_type,
        aifhf.rr_product_area,
        aifhf.rr_team,
        aifhf.rr_slack_channel,
        aifhf.rr_due_date,
        aifhf.rr_number_of_due_date_extensions,

        --automation_project
        aifhf.cxaa_request_type,
        aifhf.cxaa_root_cause,
        aifhf.cxaa_root_cause_comment,

        --product_feedback_project
        aifhf.pf_client,
        aifhf.pf_client_admin_link,
        aifhf.pf_client_tier,
        aifhf.pf_client_arr,
        aifhf.pf_churn_risk_score,
        aifhf.pf_churn_risk_justification,
        aifhf.pf_description,
        aifhf.pf_desired_solution,
        aifhf.pf_csm_priority_score,
        aifhf.pf_csm_priority_justification,
        aifhf.pf_product_vertical,
        aifhf.pf_business_unit,
        aifhf.pf_feature_location,
        aifhf.pf_possible_disadvantages,
        aifhf.pf_jira_zd_link,
        aifhf.pf_growth_opp,
        aifhf.pf_due_date,
        aifhf.pf_timestamp,
        aifhf.pf_reporter_team,
        aifhf.pf_product_team,
        aimfhf.pf_product_category,

        --ops_feedback_project
        aifhf.opsf_business_unit,
        aifhf.opsf_churn_risk_score,
        aifhf.opsf_type_of_issue,
        aifhf.opsf_issue_manager,
        aifhf.opsf_issue_owner,
        aifhf.opsf_program,
        aifhf.opsf_simplesat_id,
        aifhf.opsf_nps_issue_type,
        aifhf.opsf_nps_score,
        aifhf.opsf_nps_status,
        aifhf.opsf_nps_user_comment,
        aifhf.opsf_client_name,
        aifhf.opsf_client_segment,
        aifhf.opsf_issue_category,
        aifhf.opsf_arr,
        aifhf.opsf_org_id,
        aifhf.opsf_admin_org_link,
        aifhf.opsf_account_owner_manager,
        aifhf.opsf_vitally_note_link,
        aifhf.opsf_escalation_outcome,
        aifhf.opsf_employee_full_name,

        --payroll_project
        aifhf.psd_payroll_root_cause,
        aifhf.psd_initial_ticket_quality,
        aifhf.payroll_product_area,
        aifhf.global_payroll_area,
        aifhf.main_category_global_payroll,
        aifhf.does_the_fix_require_deployment,
        aifhf.payroll_month,
        aifhf.payroll_year,
        iff(aimfhf.psd_quality_label_reason = '', null, aimfhf.psd_quality_label_reason) as psd_quality_label_reason,

        -----active_issue_field_history_fields
        aifhf.bug_discovered_on,
        aifhf.manual_redlines_ea_change_required,
        aifhf.assigned_region_legal,
        aifhf.all_countries,
        aifhf.is_customer_request,
        aifhf.ea_redlines,
        aifhf.has_code_changes,
        aifhf.oshd_tier,
        aifhf.product_team_owning_oshd_issue,
        aifhf.oshd_cause,
        aifhf.oshd_issue_sub_category,
        aifhf.oshd_notes,
        aifhf.sop_team,
        aifhf.sop_escalate_to,
        aifhf.is_this_for_eor_or_gp,
        case
            when aifhf.oshd_team_handling in ('Technical Operations') then 'Technical Operations Team'
            when aifhf.oshd_team_handling in ('FinTech Operations') then 'FinTech Operations Team'
            else aifhf.oshd_team_handling
        end as oshd_team_handling,
        aifhf.client_name_requester,
        aifhf.ticket_start_date,
        aifhf.impact_field,
        aifhf.target_kpi,
        aifhf.ticket_size,
        case
            when coalesce(aifhf.legal_request_type, left(ilsp.issue_summary,(charindex(' - ', ilsp.issue_summary)) - 1))  in ('Employment Agreements', 'Employment Agreements redlines') then 'Employment Agreements'
            when coalesce(aifhf.legal_request_type, left(ilsp.issue_summary,(charindex(' - ', ilsp.issue_summary)) - 1))  in ('Master Service Agreements (MSA)', 'MSA Redlines') then 'Master Service Agreements (MSA)'
            when coalesce(aifhf.legal_request_type, left(ilsp.issue_summary,(charindex(' - ', ilsp.issue_summary)) - 1))  in ('Contractor Agreements', 'Commercial Agreements', 'GDPR, Privacy and Compliance', 'Immigration and Mobility', 'Recruitment Agency Contracts', 'Other') then legal_request_type
            else ilsp.issue_type
        end as legal_request_type,
        aifhf.incorrectly_requested,
        aifhf.corresponding_type_of_this_request,
        aifhf.oshd_gap_type,
        coalesce(aifhf.oshd_is_bug, false) as oshd_is_bug,
        aifhf.team_owning_the_request,
        aifhf.vitally_id as deel_user_profile_id,
        aifhf.admin_link_to_the_profile,
        aifhf.oshd_request_type2,
        aifhf.withdrawal_currency,
        aifhf.eor_main_category,
        aifhf.what_is_lacking_escalation_reason,
        aifhf.what_is_lacking_author_name,
        aifhf.what_type_of_access_is_required,
        aifhf.what_type_of_access_is_required_author_name,
        aifhf.reasons_for_handover,
        aifhf.reasons_for_handover_author_name,
        aifhf.contractor_name,
        aifhf.amount_to_be_refunded,
        substring(regexp_substr(aifhf.admin_contract_link, 'https://admin.deel.network/contracts\\W+\\w+'), len('https://admin.deel.network/contracts/')+1) as contract_oid,
        aifhf.admin_contract_link,
        aifhf.customer_tier,
        aifhf.product_line_assignment,
        aifhf.was_this_false_alarm,
        aifhf.components_health,
        aifhf.des_figma_status,
        aifhf.des_deel_ui_status,
        aifhf.des_documentation_status,
        aifhf.escalation_onhold_on_other_team,
        aifhf.onhold_on_other_team,
        coalesce(aifhf.story_points,1) as story_points,
        aifhf.issue_category,
        coalesce(aifhf.contractor_email1, aifhf.contractor_email2) as contractor_email,
        aifhf.withdrawal_provider,
        aifhf.zd_escalator,
        aifhf.zd_escalator_team,
        aifhf.zd_escalator_pod,
        aifhf.zd_escalator_age,
        aifhf.sla_target_end::timestamp as sla_target_end,
        aifhf.fincrime_type_of_review_requested,
        aifhf.fincrime_type_of_fraud_incident,
        aifhf.fincrime_accounts_count,
        aifhf.decline_reason,
        aifhf.employment_country,
        aifhf.oshd_country,
        aifhf.customer_size,
        aifhf.ec_team,
        aifhf.is_oshd_request_related_to_zd_ticket,
        aifhf.is_oshd_related_to_gp_onboarding_hris,
        aifhf.oshd_select_type_of_ticket,

        -----issue_field_history_fields
        ifhf.first_assigned_at,
        ifhf.was_ever_onhold_on_3rd_party,

        -----int_jira_changelogs_fields
        ijcf.escalated_status_update as was_escalated,
        ijcf.escalated_status_update_at as was_escalated_at,
        ijcf.times_reopened,
        ijcf.was_ever_on_3rd_party_enquiry_status,
        ijcf.last_field_update_date,
        coalesce(ijcf.number_of_assignees,0) as number_of_assignees,
        iff(ijcf.team_handling in ('DEV', 'Infra', 'Admin Team'), 'DEV', ijcf.team_handling) as team_handling,
        coalesce(ijcf.high_value, ef.high_value) as high_value,
        ijcf.escalated_to,
        ijcf.first_status_update_at,
        ijcf.first_status_update,
        ijcf.first_status_updated_by_user,
        ijcf.last_status_updated_by_user,
        bti.first_sprint_added_time,

        --Others
        ala.labels_array,
        iff(ala.labels_array::text ilike '%escalated-l3%', true, false) as is_l3_escalated,
        iff(ala.labels_array::text ilike '%escalated-engineering%', true, null) as label_was_escalated_to_engineering,
        iff(ala.labels_array::text ilike '%escalated-fintech-ops%', true, null) as label_was_escalated_to_fintechops,
        iff(ala.labels_array::text ilike '%escalated-tech-ops%', true, null) as label_was_escalated_to_techops,
        iff(ala.labels_array::text ilike '%Declined%', true, null) as label_was_declined,
        iff(ala.labels_array::text ilike '%re-opened%', true, null) as label_was_reopened,

        lif.caused_by_issue_financial_implications,
        iff(lif.caused_by_issue_ids = [], null, lif.caused_by_issue_ids) as caused_by_issue_ids,
        iff(lif.caused_by_issue_keys = [], null, lif.caused_by_issue_keys) as caused_by_issue_keys,
        iff(lif.caused_by_issue_statuses = [], null, lif.caused_by_issue_statuses) as caused_by_issue_statuses,
        lif.count_linked_hoesd_issues,
        lif.has_linked_hoesd_issues,
        pcif.ct_child_issues,
        pcif.ct_closed_child_issues,
        pcif.epic_child_earliest_start_date,
        pcif.epic_child_latest_end_date,
        sst.sla_starting_timer,
        sst.sla_starting_timer_category,
        frt.first_response_time,
        coalesce(frt.number_of_comments,0) as number_of_comments,
        lc.last_comment_date,
        bti.tpt_breached_at,
        bti.pending_requestor_breached_at,
        bti.l3_breached_at,
        case
            when ilsp.issue_type = 'Epic' and ef.epic_name is null then ilsp.issue_summary
            when ef.epic_name is null and ef.epic_value_name is null then ef.epic_parent_id_summary
            when ef.epic_name is null then ef.epic_value_name
            else ef.epic_name
        end as epic_name,
        coalesce(ef.epic_value, ef.epic_issue_id2, ef.epic_value_issue_id) as epic_issue_id,
        iff(ilsp.issue_type = 'Epic', null, coalesce(ef.epic_key, ef.epic_value_key, ef.epic_key2)) as epic_key,
        case
            when ilsp.issue_type = 'Epic' and ef.epic_name is null then ilsp.issue_summary
            when ef.epic_name is null and ef.epic_value_name is null then ef.epic_parent1_epic_name
            when ef.epic_name is null then ef.epic_value_name
            else ef.epic_name
        end as top_epic_name,
        coalesce(top_epic_issue_id, ef.epic_issue_id) as top_epic_issue_id,
        iff(ilsp.issue_type = 'Epic', null, coalesce(ef.top_epic_key, ef.epic_key, ef.epic_value_key)) as top_epic_key, ---reviewed_line reference
        case
            when ilsp.project_name in ('Contracts') and ilsp.issue_type = 'Bug'
                then 'Contracts'
            when ilsp.project_name in ('Product-EOR', 'PRODUCT-EOR', 'EOR-Employee App', 'EOR Service Desk') and ilsp.issue_type = 'Bug'
                then 'EOR'
            when ilsp.project_name in ('Admin Dashboard') and ilsp.issue_type = 'Bug'
                then 'Admin'
            when ilsp.project_name in ('Product-Integrations') and ilsp.issue_type = 'Bug'
                then 'Integrations'
            when ilsp.project_name in ('Payments') and ilsp.issue_type = 'Bug'
                then 'Payments'
            when ilsp.project_name in ('CS-DEV') and ijcf.team_handling = 'Contract Team' and ijcf.escalated_status_update = 'Escalated'
                then 'CS-DEV Contracts'
            when ilsp.project_name in ('CS-DEV') and ijcf.team_handling = 'EOR Team' and ijcf.escalated_status_update = 'Escalated'
                then 'CS-DEV EOR'
            when ilsp.project_name in ('CS-DEV') and ijcf.team_handling = 'Admin Team' and ijcf.escalated_status_update = 'Escalated'
                then 'CS-DEV Admin'
            when ilsp.project_name in ('CS-DEV') and ijcf.team_handling = 'Integrations Team' and ijcf.escalated_status_update = 'Escalated'
                then 'CS-DEV Integrations'
            when ilsp.project_name in ('CS-DEV') and ijcf.team_handling = 'Payments Team' and ijcf.escalated_status_update = 'Escalated'
                then 'CS-DEV Payments'
        end as product_bug_type, --is this one still used?
        case
            when ilsp.project_name in ('CS-DEV', 'OSHD')
                and ilsp.issue_type in ('Bug', 'TechOps - Product Bug Reporting & Technical Operations Request', 'Fintech Service Desk')
                and aifhf.has_code_changes = 1
            then 'CS Production Bug'
            --else null
        end as production_bug, --is this one still used?
        case
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%TechOps%') and (coalesce(ilsp.issue_type, aifhf.oshd_request_type2) not in ('TechOps - Deposit Refunds'))
                then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, aifhf.oshd_request_type2) like any('%EX%', '%HRX%'))
                then 'Employee Experience Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%Fintech%' and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) not ilike '%FinTech - FinCrime%')
                then 'Fintech Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%FinTech - FinCrime%'
                then 'FinCrime Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%Core Operations%' or ilsp.issue_type in ('TechOps - Deposit Refunds'))
                then 'Core Operations Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%Expansion Operations%'
                then 'Expansion Operations Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%Legal - %' and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) != 'Legal - GDPR, Privacy and Compliance'
                then 'Legal Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) = 'Legal - GDPR, Privacy and Compliance'
                then 'Data Privacy Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%Immigration and Mobility%'
                then 'Immigration and Mobility Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%Customer Success %'
                then 'Customer Success Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%Finance %'
                then 'Finance Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%RevOps - %'
                then 'RevOps Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, aifhf.oshd_request_type2) ilike '%Legal Corp - %'
                then 'Legal Corp Service Desk'
        end as ops_service_help_desk_subgroup,
        case
            when ilsp.issue_type = 'Legal - EA/Redline' and ilsp.reporter_name = 'Jira Admin' then 'on_platform'
            when ilsp.issue_type = 'Legal - EA/Redline' and (aifhf.manual_redlines_ea_change_required = 'Yes' or aifhf.manual_redlines_ea_change_required is null) then 'off_platform'
            when aifhf.ea_redlines = 'Yes' then 'off_platform'
        end as redlining_type,
        case
            when ilsp.issue_type = 'Legal - EA/Redline' and ilsp.reporter_name != 'Jira Admin' and aifhf.manual_redlines_ea_change_required = 'Yes' and aifhf.team_owning_the_request = 'HR Experience' then 'Level 3 - Escalated to HRX'
            when ilsp.issue_type = 'Legal - EA/Redline' and ilsp.reporter_name != 'Jira Admin' and aifhf.manual_redlines_ea_change_required = 'Yes' then 'Level 2 - EA change required'
            when ilsp.issue_type = 'Legal - EA/Redline' and ilsp.reporter_name != 'Jira Admin' then 'Level 1 - Manual redline request'
        end as off_platform_redlining_level,
        case
            --when oid.organization_id is not null then oid.organization_id
            when ilsp.issue_description not ilike '%admin.deel.training%' and ala.labels_array::text ilike '%Redlining%'
                then substring(regexp_substr(ilsp.issue_description, 'https://admin.deel.network/organizations\\W+\\w+'), len('https://admin.deel.network/organizations/')+1)
        end as ea_redlining_organization_id,
        case
            --when coid.contract_oid is not null then coid.contract_oid
            when ilsp.issue_description not ilike '%admin.deel.training%' and ala.labels_array::text ilike '%Redlining%'
                then substring(regexp_substr(ilsp.issue_description, 'https://admin.deel.network/contracts\\W+\\w+'), len('https://admin.deel.network/contracts/')+1)
        end as ea_redlining_contract_oid

    from
        issues_preliminary as ilsp
        left join active_issue_field_history_fields as aifhf
            on aifhf.issue_id = ilsp.issue_id
        left join active_issue_multiselect_history_fields as aimfhf
            on aimfhf.issue_id = ilsp.issue_id
        left join issue_field_history_fields as ifhf
            on ifhf.issue_id = ilsp.issue_id
        left join int_jira_changelogs_fields as ijcf
            on ijcf.issue_id = ilsp.issue_id
        left join active_labels_array as ala
            on ala.issue_id = ilsp.issue_id
        left join linked_issues_fields as lif
            on lif.issue_id = ilsp.issue_id
        left join parent_child_issues_fields as pcif
            on pcif.parent_id = ilsp.issue_id
        left join multiselect_events_inserted_at as bti
            on bti.issue_id = ilsp.issue_id
        left join epics_fields as ef
            on ilsp.issue_id = ef.epic_issue_id
        left join first_response_time as frt
            on frt.issue_id = ilsp.issue_id
        left join last_comment as lc
            on lc.issue_id = ilsp.issue_id
        left join sla_starting_timer as sst
            on sst.issue_id = ilsp.issue_id
)

select *
from final
