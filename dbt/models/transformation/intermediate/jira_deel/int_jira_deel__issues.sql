-- int_jira_deel__issues.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

{% set custom_field_id_list = ('assignee',  'customfield_13521',  'customfield_13518', 'customfield_13517', 'customfield_11196', 'customfield_11195',
                               'customfield_11145', 'customfield_11108', 'customfield_11192', 'customfield_11109', 'customfield_11193' ,
                               'customfield_11194', 'customfield_10079', 'customfield_10316', 'customfield_10000', 'customfield_10893',
                               'customfield_10012', 'customfield_10931', 'customfield_10932', 'customfield_10892', 'customfield_10894',
                               'customfield_10895', 'customfield_10891', 'customfield_11181', 'customfield_10927', 'customfield_10808',
                               'customfield_10732', 'customfield_11154', 'customfield_10011', 'customfield_10014', 'customfield_11048',
                               'customfield_11049', 'customfield_10672', 'customfield_11136', 'customfield_11053', 'customfield_10010',
                               'customfield_10010', 'customfield_10010', 'customfield_10026', 'customfield_10080', 'customfield_10485',
                               'customfield_10172', 'customfield_10015', 'customfield_10393', 'customfield_10391', 'customfield_10390',
                               'customfield_10203', 'customfield_10412', 'customfield_10413', 'customfield_10411', 'customfield_10403',
                               'customfield_10405', 'customfield_10445', 'customfield_10446', 'customfield_10458', 'customfield_10439',
                               'customfield_10460', 'customfield_10461', 'customfield_10440', 'customfield_10443', 'customfield_10462',
                               'customfield_10466', 'customfield_10463', 'customfield_10441', 'customfield_10449', 'customfield_10438',
                               'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10665',
                               'customfield_10705', 'customfield_10749', 'customfield_10706', 'customfield_10748', 'customfield_10747',
                               'customfield_10708', 'customfield_10714', 'customfield_10709', 'customfield_10712', 'customfield_10717',
                               'customfield_10707', 'customfield_10711', 'customfield_10716', 'customfield_10713', 'customfield_10715',
                               'customfield_10828', 'customfield_10411', 'customfield_10437', 'customfield_10136', 'customfield_10197',
                               'customfield_10416', 'customfield_10494', 'customfield_10808', 'customfield_10645', 'customfield_10010',
                               'customfield_10459', 'customfield_10685', 'customfield_10627', 'customfield_10702', 'customfield_10736',
                               'customfield_10910', 'customfield_10213', 'customfield_10745', 'customfield_11249', 'customfield_10384',
                               'customfield_10678', 'customfield_11253', 'customfield_10410', 'customfield_10310', 'customfield_10903',
                               'customfield_10835', 'customfield_10879', 'customfield_10938', 'customfield_10777', 'customfield_11226',
                               'customfield_12417', 'customfield_12384', 'customfield_10023', 'customfield_11025', 'customfield_10125',
                               'customfield_10288', 'customfield_10294', 'customfield_10289', 'customfield_10290', 'customfield_10291',
                               'customfield_10293', 'customfield_10295', 'customfield_10298', 'customfield_10299', 'customfield_10301',
                               'customfield_10297', 'customfield_10283', 'customfield_11356', 'customfield_10303', 'customfield_10304',
                               'customfield_10305', 'customfield_12408', 'customfield_12454','customfield_12452','customfield_12453',
                               'customfield_11225', 'customfield_12541', 'customfield_12520', 'customfield_12545', 'customfield_12479',
                               'customfield_12478', 'customfield_10204', 'customfield_10282', 'customfield_12436', 'customfield_12411',
                               'customfield_12443', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883',
                               'customfield_10980', 'customfield_10675', 'customfield_10788', 'customfield_10787', 'customfield_10615',
                               'customfield_12456', 'customfield_10937', 'customfield_10611', 'customfield_12655', 'customfield_12657',
                               'customfield_11088', 'customfield_10767', 'customfield_12692', 'customfield_12704', 'customfield_12705',
                               'customfield_12656', 'customfield_12721', 'customfield_12862', 'customfield_12722', 'customfield_12864',
                               'customfield_12730', 'customfield_12731', 'description', 'customfield_12726', 'customfield_12725',
                               'customfield_12727', 'customfield_12729', 'customfield_12732', 'customfield_12733',
                               'customfield_12734', 'customfield_12735', 'customfield_12737', 'customfield_12738', 'duedate',
                               'customfield_12894', 'customfield_12814', 'customfield_12817', 'customfield_12890', 'customfield_12918',
                               'customfield_12917', 'customfield_12921', 'customfield_12944', 'customfield_12942', 'customfield_12943',
                               'customfield_12948', 'customfield_12945', 'customfield_12915', 'customfield_12981', 'customfield_11210',
                               'customfield_10940', 'customfield_12469', 'customfield_10652', 'customfield_11055', 'customfield_11167',
                               'customfield_10167', 'customfield_11232', 'customfield_11233', 'customfield_12607', 'customfield_10667',
                               'customfield_10577', 'customfield_12773', 'customfield_11306', 'customfield_13678', 'customfield_13699',
                               'customfield_13167', 'customfield_12196', 'customfield_12837', 'customfield_12869', 'customfield_13706',
                               'customfield_13708', 'customfield_13753', 'customfield_13703', 'customfield_13710', 'customfield_13702',
                               'customfield_13701', 'customfield_13704', 'customfield_13709', 'customfield_13689', 'customfield_13777',
                               'customfield_10513', 'customfield_13780', 'customfield_10429', 'customfield_13819', 'customfield_13799',
                                'customfield_13923', 'customfield_13863', 'customfield_13864', 'customfield_13930', 'customfield_13929',
                               'customfield_13840', 'customfield_13844', 'customfield_13842', 'customfield_13868', 'customfield_13962',
                               'customfield_13869', 'customfield_13867', 'customfield_13870', 'customfield_13921', 'customfield_13922',
                                'customfield_14013', 'customfield_14014', 'customfield_14015', 'customfield_14032', 'customfield_14058',
                                'customfield_14074', 'customfield_14076', 'customfield_14075', 'customfield_14084', 'customfield_14078',
                                'customfield_12488', 'customfield_14079', 'customfield_14083', 'customfield_14080', 'customfield_14081',
                                'customfield_14082', 'customfield_13790', 'customfield_13977', 'customfield_13976', 'customfield_13974',
                               'customfield_13975','customfield_13973', 'customfield_13318', 'customfield_12524', 'customfield_11189',
                               'customfield_11188', 'customfield_13984', 'customfield_13802', 'customfield_13800', 'customfield_13805',
                              'customfield_13803', 'customfield_13801', 'customfield_10496', 'customfield_14092' , 'customfield_14095',
                               'customfield_14025', 'customfield_14026', 'customfield_14028', 'customfield_14027', 'customfield_14124',
                              'customfield_14125', 'customfield_14126', 'customfield_14127', 'customfield_13954', 'customfield_12985',
                              'customfield_12488', 'customfield_12986', 'customfield_11343', 'customfield_14167', 'customfield_14172',
                              'customfield_14173', 'customfield_14174', 'customfield_14114', 'customfield_14115', 'timespent', 'customfield_14202',
                              'customfield_12993', 'customfield_14242', 'customfield_14252', 'customfield_14289', 'customfield_14291',
                              'customfield_14244', 'customfield_14207', 'customfield_14234', 'customfield_12842', 'customfield_10761',
                            'customfield_14243', 'customfield_14237', 'customfield_14248', 'customfield_10978', 'customfield_14236',
                            'customfield_10577', 'customfield_14238', 'customfield_14239', 'customfield_14240',
                            'customfield_14286', 'customfield_14287', 'customfield_14288', 'customfield_14246', 'customfield_14247',
                            'customfield_14249', 'customfield_14250', 'customfield_14251', 'customfield_13132', 'customfield_14193',
                            'customfield_14308', 'customfield_14310', 'customfield_14309', 'customfield_14292', 'customfield_14400',
                            'customfield_12435', 'customfield_14405', 'customfield_13734', 'customfield_14438', 'customfield_12982',
                            'customfield_11275', 'customfield_14008', 'customfield_14009', 'customfield_13467', 'customfield_13470',
                            'customfield_13471', 'customfield_13737', 'customfield_13739', 'customfield_13740', 'customfield_14417',
                            'customfield_14418', 'customfield_14419', 'customfield_14420', 'customfield_14421', 'customfield_14422',
                            'customfield_14423', 'customfield_14424', 'customfield_14425', 'customfield_14426', 'customfield_14428',
                            'customfield_14415', 'customfield_14427', 'customfield_13448', 'customfield_14481', 'customfield_13900',
                            'customfield_14540', 'customfield_14541', 'customfield_14502', 'customfield_14503', 'customfield_14504',
                            'customfield_14505', 'customfield_14509', 'customfield_14510', 'customfield_14594', 'customfield_14595',
                            'customfield_14596', 'customfield_14597', 'customfield_14598', 'customfield_14599', 'customfield_14600',
                            'customfield_14601', 'customfield_14602', 'customfield_14603', 'customfield_14604'
                              ) %}

{% set oshd_subcategory_field_id_list = ('customfield_10463', 'customfield_10445', 'customfield_10446', 'customfield_10458', 'customfield_10439',
                                         'customfield_10460', 'customfield_10461', 'customfield_10440', 'customfield_10443', 'customfield_10462',
                                         'customfield_10466', 'customfield_10441', 'customfield_10449', 'customfield_10438', 'customfield_10444',
                                         'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10665', 'customfield_10705',
                                         'customfield_14032', 'customfield_13954', 'customfield_11275', 'customfield_13132', 'customfield_12982') %}

{% set l2_and_l3_main_or_sub_category_field_id_list = ('customfield_10777', 'customfield_12443', 'customfield_10627', 'customfield_11213',
                                                       'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980',
                                                       'customfield_10460', 'customfield_10461', 'customfield_10463', 'customfield_10675',
                                                       'customfield_10441', 'customfield_10788', 'customfield_10787', 'customfield_10438',
                                                       'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454',
                                                       'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611') %}


with issue_field_history as ( -- noqa: PRS
    select *
    from {{ ref('stg_jira_deel__issue_field_history') }} -- noqa: PRS
    where field_id in {{ custom_field_id_list }}
),

active_issue_field_history as (
    select
        *,
        iff(
            field_id in {{ oshd_subcategory_field_id_list }}, (rank() over (partition by issue_id order by issue_id, field_updated_at)), null
        ) as oshd_subcategory_field_updated_order_asc,
        iff(
            field_id in {{ l2_and_l3_main_or_sub_category_field_id_list }},
            (rank() over (partition by issue_id order by issue_id, field_updated_at)),
            null
        ) as l2_and_l3_main_or_sub_category_field_updated_order_asc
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
        iff(
            field_name = 'Status' and created_at != field_updated_at,
            rank() over (partition by issue_id, field_name order by field_updated_at asc),
            null
        ) as status_update_order_asc,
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
    select source_epic.*
    from {{ ref('stg_jira_deel__epic') }} as source_epic
        left join issue as issues
            on source_epic.epic_issue_id = issues.issue_id
    where issues._fivetran_deleted = false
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
        jira_user.id as user_id,
        listagg(jira_user_group.group_name, ', ') as user_groups
    from
        jira_user as jira_user
        left join jira_user_group as jira_user_group
            on jira_user.id = jira_user_group.user_id
    where
        jira_user_group.group_name in (
            'Customer Support', 'product', 'Payroll Managers', 'Sales', 'Customer Success', 'Expansion Operations',
            'FinCrime Operations', 'Business Operation', 'People Team', 'Finance', 'FinTech & Platform Ops', 'Data & Analytics', 'Growth Team',
            'CX App & Automation Ops',
            'Legal Operations',
            'Core Ops',
            'Global Mobility',
            'Employee Experience',
            'HR Experience',
            'Revenue Operations',
            'Technical Operations', 'CS', 'salesss'
        )
    group by 1
),

issues_preliminary as ( --preliminary issues join to use key fields in other CTEs before final join
    select
        issues.issue_id,
        issues.created_at,
        issues.due_date as due_date,
        issues.key as issue_key,
        issues.summary as issue_summary,
        issues.description as issue_description,
        iff(status_category.name = 'Done', coalesce(issues.resolved, issues.status_category_changed), issues.resolved) as resolved_at,
        issues.parent_id,
        resolution.name as resolution,
        project.key as project_key,
        project.project_name,
        iff(project.name in ('Home', 'Treasury'), 'Product', proca.name) as project_category,
        coalesce(priority.priority, 'No priority') as priority,
        coalesce(priority.priority_order, '5) No priority') as priority_order,
        status_category.name as status_category,
        status.status_name,
        issue_type.issue_type,
        user1.user_name as assignee_name,
        user1.email as assignee_email,
        user3.id as reporter_id,
        user2.user_name as lead_name,
        user3.user_name as reporter_name,
        user3.email as reporter_email,
        jira_user_group.group_name as user_group_dev,
        iff(jira_user_group3.group_name in ('Employee Experience', 'HR Experience'), true, false) as is_reporter_employee_experience,
        uga_rep.user_groups as reporter_groups,
        request_type.name as form_name

    from -- noqa: PRS
        issue as issues
        left join resolution as resolution
            on issues.resolution = resolution.id
        left join project as project
            on issues.project = project.id
        left join project_category as proca
            on project.project_category_id = proca.id
        left join priority as priority
            on issues.priority = priority.id
        left join status as status
            on issues.status = status.id
        left join status_category as status_category
            on status.status_category_id = status_category.id
        left join issue_type as issue_type
            on issues.issue_type = issue_type.id
        left join jira_user as user1
            on issues.assignee = user1.id
        left join jira_user as user2
            on project.lead_id = user2.id
        left join jira_user as user3
            on issues.reporter = user3.id
        left join jira_user_group as jira_user_group
            on
                user1.id = jira_user_group.user_id
                and lower(jira_user_group.group_name) = 'dev'
        left join jira_user_group as jira_user_group3
            on
                user3.id = jira_user_group3.user_id
                and jira_user_group3.group_name in ('Employee Experience', 'HR Experience')
        left join request as request
            on issues.issue_id = request.issue_id
        left join request_type as request_type
            on request.request_type_id = request_type.request_id
        left join user_group_array as uga_rep
            on issues.reporter = uga_rep.user_id
),

active_issue_field_history_fields as ( --retrieve all active_issue_field_history fields
    select
        active_fh.issue_id,
        --l2_and_l3_main_or_sub_category logic
        min(iff(
            active_fh.field_id in {{ oshd_subcategory_field_id_list }}
            and field_opt.field_option_name is not null and active_fh.oshd_subcategory_field_updated_order_asc = 1, field_opt.field_option_name, null
        )) as oshd_subcategory,
        min(iff(active_fh.field_id in (
            'customfield_10749', 'customfield_10706', 'customfield_10748', 'customfield_10747',
            'customfield_10708', 'customfield_10714', 'customfield_10709', 'customfield_10712',
            'customfield_10717', 'customfield_10707', 'customfield_10711', 'customfield_10716',
            'customfield_10713', 'customfield_10715', 'customfield_10828'
        )
        and field_opt.field_option_name is not null, field_opt.field_option_name, null)) as oshd_subcategory_2,
        min(iff(
            active_fh.field_id in {{ l2_and_l3_main_or_sub_category_field_id_list }} and field_opt.field_option_name is not null
            and active_fh.l2_and_l3_main_or_sub_category_field_updated_order_asc = 1, field_opt.field_option_name, null
        )) as l2_and_l3_main_or_sub_category,
        min(iff(active_fh.field_id = 'customfield_12417', field_opt.field_option_name, null)) as issue_domain,
        --go_to_market_project
        min(iff(active_fh.field_id = 'customfield_10893', active_fh.value, null))::date as current_release_date,
        min(iff(active_fh.field_id = 'customfield_10012', field_opt.field_option_name, null)) as release_status,
        min(iff(active_fh.field_id = 'customfield_10931', active_fh.value, null)) as release_pm,
        min(iff(active_fh.field_id = 'customfield_10932', active_fh.value, null)) as product_ops,
        min(iff(active_fh.field_id = 'customfield_10892', field_opt.field_option_name, null)) as release_tier,
        min(iff(active_fh.field_id in ('customfield_10891', 'customfield_10877', 'customfield_11174'), field_opt.field_option_name, null))
            as gtm_item,
        min(iff(active_fh.field_id = 'customfield_11181', field_opt.field_option_name, null)) as financial_implications,
        min(iff(active_fh.field_id = 'customfield_12607', field_opt.field_option_name, null)) as gtm_product_vertical,
        min(iff(active_fh.field_id = 'customfield_13703', field_opt.field_option_name, null)) as gtm_product_sla_compliance,
        min(iff(active_fh.field_id = 'customfield_13710', field_opt.field_option_name, null)) as gtm_product_governance_compliance,
        min(iff(active_fh.field_id = 'customfield_13702', field_opt.field_option_name, null)) as gtm_product_governance_epic_delays,
        min(iff(active_fh.field_id = 'customfield_13701', field_opt.field_option_name, null)) as gtm_product_governance_closed_tickets,
        min(iff(active_fh.field_id = 'customfield_13704', field_opt.field_option_name, null)) as gtm_stakeholder_governance_closed_tickets,
        min(iff(active_fh.field_id = 'customfield_13709', field_opt.field_option_name, null)) as gtm_successful_compliance,
        min(iff(active_fh.field_id = 'customfield_13689', field_opt.field_option_name, null)) as gtm_ticket_type,
        min(iff(active_fh.field_id = 'customfield_13900', field_opt.field_option_name, null)) as gtm_stakeholder_ticket_type,
        min(iff(active_fh.field_id = 'customfield_13777', field_opt.field_option_name, null)) as gtm_stakeholder_governance_team_level_compliance,
        min(iff(active_fh.field_id = 'customfield_13799', active_fh.value, null)) as gtm_product_team,
        min(iff(active_fh.field_id = 'customfield_13863', field_opt.field_option_name, null)) as gtm_release_type,
        min(iff(active_fh.field_id = 'customfield_13864', field_opt.field_option_name, null)) as gtm_rollout_plan,
        min(iff(active_fh.field_id = 'customfield_13930', jira_user3.user_name, null)) as gtm_product_director,
        min(iff(active_fh.field_id = 'customfield_13929', jira_user3.user_name, null)) as gtm_product_ops_manager,
        min(iff(active_fh.field_id = 'customfield_13840', active_fh.value, null)) as gtm_success_metric,
        min(iff(active_fh.field_id = 'customfield_13844', active_fh.value, null)) as gtm_looker_metric,
        min(iff(active_fh.field_id = 'customfield_13842', field_opt.field_option_name, null)) as gtm_success_status,
        min(iff(active_fh.field_id = 'customfield_13962', active_fh.value, null)) as gtm_who_is_impacted_additional_details,
        min(iff(active_fh.field_id = 'customfield_13869', active_fh.value, null)) as gtm_who_is_not_impacted,
        min(iff(active_fh.field_id = 'customfield_13867', active_fh.value, null)) as gtm_rollout_plan_details,
        min(iff(active_fh.field_id = 'customfield_13870', field_opt.field_option_name, null)) as gtm_confirm_if_any_implications_associated,
        min(iff(active_fh.field_id = 'customfield_14594', active_fh.value, null)) as gtm_release_friendly_name,
        min(iff(active_fh.field_id = 'customfield_14595', active_fh.value, null)) as gtm_comms_date_1,
        min(iff(active_fh.field_id = 'customfield_14596', active_fh.value, null)) as gtm_comms_date_2,
        min(iff(active_fh.field_id = 'customfield_14597', active_fh.value, null)) as gtm_comms_date_3,
        min(iff(active_fh.field_id = 'customfield_14598', active_fh.value, null)) as gtm_comms_date_4,
        min(iff(active_fh.field_id = 'customfield_14599', active_fh.value, null)) as gtm_comms_date_5,
        min(iff(active_fh.field_id = 'customfield_14600', field_opt.field_option_name, null)) as gtm_release_require_comms_to_be_sent,
        min(iff(active_fh.field_id = 'customfield_14601', active_fh.value, null)) as gtm_comms_notes,
        min(iff(active_fh.field_id = 'customfield_14602', field_opt.field_option_name, null)) as gtm_release_caused_by_compliance_reason,
        min(iff(active_fh.field_id = 'customfield_14603', active_fh.value, null)) as gtm_compliance_related_details,
        min(iff(active_fh.field_id = 'customfield_14604', field_opt.field_option_name, null)) as gtm_release_impact_scale,
        --global_mobility_project
        min(iff(active_fh.field_id = 'customfield_12520', active_fh.value, null)) as gm_contract_id,
        min(iff(active_fh.field_id = 'customfield_11145', field_opt.field_option_name, null)) as gm_country,
        min(iff(active_fh.field_id = 'customfield_12545', field_opt.field_option_name, null)) as gm_internal_visa,
        min(iff(active_fh.field_id = 'customfield_11108', active_fh.value, null)) as gm_visa_issuance_date,
        min(iff(active_fh.field_id = 'customfield_11109', active_fh.value, null)) as gm_visa_expiration_date,
        min(iff(active_fh.field_id = 'customfield_11192', active_fh.value, null)) as gm_pa_fee_invoice_issued_date,
        min(iff(active_fh.field_id = 'customfield_11193', active_fh.value, null)) as gm_dep_fee_invoice_issued_date,
        min(iff(active_fh.field_id = 'customfield_11194', active_fh.value, null)) as gm_gov_fee_invoice_issued_date,
        min(iff(active_fh.field_id = 'customfield_11195', active_fh.value, null)) as gm_doc_fee_invoice_issued_date,
        min(iff(active_fh.field_id = 'customfield_11196', active_fh.value, null)) as gm_cancellation_fee_invoice_issued_date,
        min(iff(active_fh.field_id = 'customfield_11232', field_opt.field_option_name, null)) as gm_request_type,
        min(iff(active_fh.field_id = 'customfield_11233', field_opt.field_option_name, null)) as gm_request_subtype,
        min(iff(active_fh.field_id = 'customfield_13517', field_opt.field_option_name, null)) as global_mobility_quarter,
        min(iff(active_fh.field_id = 'customfield_14310', field_opt.field_option_name, null)) as global_mobility_work_type,
        min(iff(active_fh.field_id = 'customfield_13521', field_opt.field_option_name, null)) as global_mobility_work_reason,
        min(iff(active_fh.field_id = 'customfield_14202', field_opt.field_option_name, null)) as global_mobility_ticket_category,
        min(iff(active_fh.field_id = 'customfield_14308', field_opt.field_option_name, null)) as global_mobility_team,
        min(iff(active_fh.field_id = 'customfield_14309', field_opt.field_option_name, null)) as global_mobility_environment,
        --risk_reporting_project
        min(iff(active_fh.field_id = 'customfield_10125', field_opt.field_option_name, null)) as rr_department,
        min(iff(active_fh.field_id = 'customfield_10288', field_opt.field_option_name, null)) as rr_what_kind_of_op_risk,
        min(iff(active_fh.field_id = 'customfield_10294', field_opt.field_option_name, null)) as rr_data_breach_has_occured,
        min(iff(active_fh.field_id = 'customfield_10289', field_opt.field_option_name, null)) as rr_kind_of_third_party_risk,
        min(iff(active_fh.field_id = 'customfield_10290', field_opt.field_option_name, null)) as rr_kind_of_tech_risk,
        min(iff(active_fh.field_id = 'customfield_10291', field_opt.field_option_name, null)) as rr_kind_of_data_risk,
        min(iff(active_fh.field_id = 'customfield_10293', field_opt.field_option_name, null)) as rr_kind_of_regulotaroy_risk,
        min(iff(active_fh.field_id = 'customfield_10295', field_opt.field_option_name, null)) as rr_kind_of_data_breach,
        min(iff(active_fh.field_id = 'customfield_10298', field_opt.field_option_name, null)) as rr_description_of_impact,
        min(iff(active_fh.field_id = 'customfield_10299', field_opt.field_option_name, null)) as rr_usd_amount_financial_impact,
        min(iff(active_fh.field_id = 'customfield_10301', field_opt.field_option_name, null)) as rr_number_of_users_affected,
        min(iff(active_fh.field_id = 'customfield_10297', field_opt.field_option_name, null)) as rr_impact_type,
        min(iff(active_fh.field_id = 'customfield_10283', field_opt.field_option_name, null)) as rr_risk_severity,
        min(iff(active_fh.field_id = 'customfield_11356', field_opt.field_option_name, null)) as rr_risk_probability,
        min(iff(active_fh.field_id = 'customfield_10303', field_opt.field_option_name, null)) as rr_actions_taken_to_remedy,
        min(iff(active_fh.field_id = 'customfield_10304', field_opt.field_option_name, null)) as rr_describe_actions_taken,
        min(iff(active_fh.field_id = 'customfield_10305', field_opt.field_option_name, null)) as rr_describe_planned_actions,
        min(iff(active_fh.field_id = 'customfield_12408', field_opt.field_option_name, null)) as rr_final_risk_event_score,
        min(iff(active_fh.field_id = 'customfield_10204', field_opt.field_option_name, null)) as rr_product_area,
        min(iff(active_fh.field_id = 'customfield_10282', field_opt.field_option_name, null)) as rr_risk_type,
        min(iff(active_fh.field_id = 'customfield_12436', field_opt.field_option_name, null)) as rr_mass_terminations,
        min(iff(active_fh.field_id = 'customfield_12478', jira_user3.user_name, null)) as rr_risk_owner_name,
        min(iff(active_fh.field_id = 'customfield_12479', jira_user3.user_name, null)) as rr_risk_manager_name,
        min(iff(active_fh.field_id = 'customfield_12655', field_opt.field_option_name, null)) as rr_team,
        min(iff(active_fh.field_id = 'customfield_11088', active_fh.value, null)) as rr_slack_channel,
        min(iff(active_fh.field_id = 'customfield_10767', active_fh.value, null)) as rr_due_date,
        min(iff(active_fh.field_id = 'customfield_13678', active_fh.value, null)) as rr_number_of_due_date_extensions,
        min(iff(active_fh.field_id = 'customfield_13921', field_opt.field_option_name, null)) as rr_score_accuracy,
        min(iff(active_fh.field_id = 'customfield_13922', field_opt.field_option_name, null)) as rr_quality_of_context,
        --cxaa_project
        min(iff(active_fh.field_id = 'customfield_12692', field_opt.field_option_name, null)) as cxaa_request_type,
        min(iff(active_fh.field_id = 'customfield_12704', field_opt.field_option_name, null)) as cxaa_root_cause,
        min(iff(active_fh.field_id = 'customfield_12705', field_opt.field_option_name, null)) as cxaa_root_cause_comment,
        min(iff(active_fh.field_id = 'customfield_14502', field_opt.field_option_name, null)) as cxaa_system,
        min(iff(active_fh.field_id = 'customfield_14503', field_opt.field_option_name, null)) as cxaa_system_ai_subcategory,
        min(iff(active_fh.field_id = 'customfield_14504', field_opt.field_option_name, null)) as cxaa_system_jira_subcategory,
        min(iff(active_fh.field_id = 'customfield_14505', field_opt.field_option_name, null)) as cxaa_system_slack_subcategory,
        min(iff(active_fh.field_id = 'customfield_14509', field_opt.field_option_name, null)) as cxaa_system_zapier_subcategory,
        min(iff(active_fh.field_id = 'customfield_14510', field_opt.field_option_name, null)) as cxaa_system_zendesk_subcategory,
        --product_feedback_project
        min(iff(active_fh.field_id = 'customfield_12721', active_fh.value, null)) as pf_client,
        min(iff(active_fh.field_id = 'customfield_12862', active_fh.value, null)) as pf_client_admin_link,
        min(iff(active_fh.field_id = 'customfield_12722', active_fh.value, null)) as pf_client_tier,
        min(iff(active_fh.field_id = 'customfield_12864', active_fh.value, null)) as pf_client_arr,
        min(iff(active_fh.field_id = 'customfield_12730', field_opt.field_option_name, null)) as pf_churn_risk_score,
        min(iff(active_fh.field_id = 'customfield_12731', active_fh.value, null)) as pf_churn_risk_justification,
        min(iff(active_fh.field_id = 'description', active_fh.value, null)) as pf_description,
        min(iff(active_fh.field_id = 'customfield_12726', active_fh.value, null)) as pf_desired_solution,
        min(iff(active_fh.field_id = 'customfield_12725', field_opt.field_option_name, null)) as pf_csm_priority_score,
        min(iff(active_fh.field_id = 'customfield_12727', active_fh.value, null)) as pf_csm_priority_justification,
        min(iff(active_fh.field_id = 'customfield_12732', field_opt.field_option_name, null)) as pf_product_vertical,
        min(iff(active_fh.field_id = 'customfield_12733', field_opt.field_option_name, null)) as pf_business_unit,
        min(iff(active_fh.field_id = 'customfield_12734', active_fh.value, null)) as pf_feature_location,
        min(iff(active_fh.field_id = 'customfield_12735', active_fh.value, null)) as pf_possible_disadvantages,
        min(iff(active_fh.field_id = 'customfield_12737', active_fh.value, null)) as pf_jira_zd_link,
        min(iff(active_fh.field_id = 'customfield_12738', active_fh.value, null)) as pf_growth_opp,
        min(iff(active_fh.field_id = 'duedate', active_fh.value, null)) as pf_due_date,
        min(iff(active_fh.field_id = 'customfield_12894', active_fh.value, null)) as pf_timestamp,
        min(iff(active_fh.field_id = 'customfield_12915', field_opt.field_option_name, null)) as pf_reporter_team,
        min(iff(active_fh.field_id = 'customfield_12773', active_fh.value, null)) as pf_product_team,
        min(iff(active_fh.field_id = 'customfield_14058', active_fh.value, null)) as pf_closed_lost_deal_link,
        min(iff(active_fh.field_id = 'customfield_14481', field_opt.field_option_name, null)) as pf_product_roadmap_candidate_for,
        --product_customer_interview_project
        min(iff(active_fh.field_id = 'customfield_13737', field_opt.field_option_name, null)) as pci_interview_type,
        min(iff(active_fh.field_id = 'customfield_14427', field_opt.field_option_name, null)) as pci_product_vertical,
        min(iff(active_fh.field_id = 'customfield_14428', field_opt.field_option_name, null)) as pci_product_team_list,
        min(iff(active_fh.field_id = 'customfield_13467', active_fh.value, null)) as pci_interview_insights,
        min(iff(active_fh.field_id = 'customfield_13470', active_fh.value, null)) as pci_interview_date,
        min(iff(active_fh.field_id = 'customfield_13471', active_fh.value, null)) as pci_interview_recording_link,
        min(iff(active_fh.field_id = 'customfield_14415', field_opt.field_option_name, null)) as pci_interview_outcome,
        min(iff(active_fh.field_id = 'customfield_13448', active_fh.value, null)) as pci_client_name,
        min(iff(active_fh.field_id = 'customfield_13739', active_fh.value, null)) as pci_worker_id,
        min(iff(active_fh.field_id = 'customfield_13740', active_fh.value, null)) as pci_worker_name,
        min(iff(active_fh.field_id = 'customfield_14417', active_fh.value, null)) as pci_comment1,
        min(iff(active_fh.field_id = 'customfield_14426', active_fh.value, null)) as pci_comment2,
        min(iff(active_fh.field_id = 'customfield_14425', active_fh.value, null)) as pci_comment3,
        min(iff(active_fh.field_id = 'customfield_14424', active_fh.value, null)) as pci_comment4,
        min(iff(active_fh.field_id = 'customfield_14423', active_fh.value, null)) as pci_comment5,
        min(iff(active_fh.field_id = 'customfield_14418', active_fh.value, null)) as pci_url5,
        min(iff(active_fh.field_id = 'customfield_14419', active_fh.value, null)) as pci_url4,
        min(iff(active_fh.field_id = 'customfield_14420', active_fh.value, null)) as pci_url3,
        min(iff(active_fh.field_id = 'customfield_14421', active_fh.value, null)) as pci_url2,
        min(iff(active_fh.field_id = 'customfield_14422', active_fh.value, null)) as pci_url1,
        --ops_feedback_project
        min(iff(active_fh.field_id = 'customfield_12814', field_opt.field_option_name, null)) as opsf_business_unit,
        min(iff(active_fh.field_id = 'customfield_12817', field_opt.field_option_name, null)) as opsf_churn_risk_score,
        min(iff(active_fh.field_id = 'customfield_12890', field_opt.field_option_name, null)) as opsf_type_of_issue,
        min(iff(active_fh.field_id = 'customfield_12918', jira_user3.user_name, null)) as opsf_issue_manager,
        min(iff(active_fh.field_id = 'customfield_12917', jira_user3.user_name, null)) as opsf_issue_owner,
        min(iff(active_fh.field_id = 'customfield_12921', field_opt.field_option_name, null)) as opsf_program,
        min(iff(active_fh.field_id = 'customfield_10577', active_fh.value, null)) as opsf_client_name,
        min(iff(active_fh.field_id = 'customfield_12993', active_fh.value, null)) as opsf_customer_email,
        min(iff(active_fh.field_id = 'customfield_13699', field_opt.field_option_name, null)) as opsf_client_segment,
        min(iff(active_fh.field_id = 'customfield_13167', active_fh.value, null)) as opsf_issue_category,
        min(iff(active_fh.field_id = 'customfield_12196', active_fh.value, null)) as opsf_arr,
        min(iff(active_fh.field_id = 'customfield_12837', active_fh.value, null)) as opsf_org_id,
        min(iff(active_fh.field_id = 'customfield_12869', active_fh.value, null)) as opsf_admin_org_link,
        min(iff(active_fh.field_id = 'customfield_13706', jira_user3.user_name, null)) as opsf_account_owner_manager,
        min(iff(active_fh.field_id = 'customfield_13708', active_fh.value, null)) as opsf_vitally_note_link,
        min(iff(active_fh.field_id = 'customfield_13753', field_opt.field_option_name, null)) as opsf_escalation_outcome,
        min(iff(active_fh.field_id = 'customfield_10513', jira_user3.user_name, null)) as opsf_employee_full_name,
        min(iff(active_fh.field_id = 'customfield_14167', field_opt.field_option_name, null)) as opsf_driver,
        min(iff(active_fh.field_id = 'customfield_14248', active_fh.value, null)) as opsf_case_summary,
        min(iff(active_fh.field_id = 'customfield_14541', active_fh.value, null)) as opsf_deel_credits_amount,
        --ops_feedback_project -NPS
        min(iff(active_fh.field_id = 'customfield_12944', active_fh.value, null)) as opsf_simplesat_id,
        min(iff(active_fh.field_id = 'customfield_14289', active_fh.value::integer, null)) as opsf_simplesat_survey_id,
        min(iff(active_fh.field_id = 'customfield_12942', field_opt.field_option_name, null)) as opsf_nps_issue_type,
        min(iff(active_fh.field_id = 'customfield_12943', field_opt.field_option_name, null)) as opsf_nps_score,
        min(iff(active_fh.field_id = 'customfield_14252', active_fh.value, null)) as opsf_nps_rating,
        min(iff(active_fh.field_id = 'customfield_12948', active_fh.value, null)) as opsf_nps_status,
        min(iff(active_fh.field_id = 'customfield_12945', active_fh.value, null)) as opsf_nps_user_comment,
        min(iff(active_fh.field_id = 'customfield_14242', field_opt.field_option_name, null)) as opsf_nps_user_turned_promoter,
        min(iff(active_fh.field_id = 'customfield_14291', active_fh.value, null)) as is_opsf_nps_ai_response_related_to_phone_support,
        min(iff(active_fh.field_id = 'customfield_14286', field_opt.field_option_name, null)) as opsf_nps_first_call_result,
        min(iff(active_fh.field_id = 'customfield_14287', field_opt.field_option_name, null)) as opsf_nps_first_email_result,
        min(iff(active_fh.field_id = 'customfield_14288', field_opt.field_option_name, null)) as opsf_nps_second_call_result,
        --ops_feedback_project -Support Fast Lane
        min(iff(active_fh.field_id = 'customfield_14244', field_opt.field_option_name, null)) as opsf_support_fast_lane_type,
        min(iff(active_fh.field_id = 'customfield_14207', field_opt.field_option_name, null)) as opsf_support_fast_lane_reason,
        min(iff(active_fh.field_id = 'customfield_14234', field_opt.field_option_name, null)) as opsf_support_fast_lane_request_type,
        min(iff(active_fh.field_id = 'customfield_12842', active_fh.value, null)) as opsf_support_fast_lane_link,
        min(iff(active_fh.field_id = 'customfield_10761', active_fh.value, null)) as opsf_support_fast_lane_customer_email,
        min(iff(active_fh.field_id = 'customfield_14243', jira_user3.user_name, null)) as opsf_support_fast_lane_awaiting_action_from,
        min(iff(active_fh.field_id = 'customfield_14237', active_fh.value, null)) as opsf_support_fast_lane_decline_reason,
        min(iff(active_fh.field_id = 'customfield_10978', active_fh.value, null)) as opsf_support_fast_lane_what_went_wrong,
        min(iff(active_fh.field_id = 'customfield_14236', jira_user3.user_name, null)) as opsf_support_fast_lane_rc_contributor,
        --ops_feedback_project -GTM Fast Lane
        min(iff(active_fh.field_id = 'customfield_14238', field_opt.field_option_name, null)) as opsf_gtm_fast_lane_customer_type,
        min(iff(active_fh.field_id = 'customfield_14239', field_opt.field_option_name, null)) as opsf_gtm_fast_lane_question_topic,
        min(iff(active_fh.field_id = 'customfield_14240', field_opt.field_option_name, null)) as opsf_gtm_fast_lane_salesforce_stage,
        --ops_feedback_project -Company Trust
        min(iff(active_fh.field_id = 'customfield_14246', field_opt.field_option_name, null)) as opsf_company_trust_status_category,
        min(iff(active_fh.field_id = 'customfield_14247', active_fh.value, null)) as opsf_company_trust_customer_joined_date,
        min(iff(active_fh.field_id = 'customfield_14249', active_fh.value, null)) as opsf_company_trust_escalation_topic,
        min(iff(active_fh.field_id = 'customfield_14250', field_opt.field_option_name, null)) as opsf_company_trust_severity,
        min(iff(active_fh.field_id = 'customfield_14251', active_fh.value, null)) as opsf_company_trust_rating,
        --payroll_service_desk
        min(iff(active_fh.field_id = 'customfield_11210', field_opt.field_option_name, null)) as psd_payroll_root_cause,
        min(iff(active_fh.field_id = 'customfield_10940', field_opt.field_option_name, null)) as psd_initial_ticket_quality,
        min(iff(active_fh.field_id = 'customfield_10938', field_opt.field_option_name, null)) as payroll_product_area,
        min(iff(active_fh.field_id = 'customfield_11225', field_opt.field_option_name, null)) as global_payroll_area,
        min(iff(active_fh.field_id = 'customfield_10777', field_opt.field_option_name, null)) as main_category_global_payroll,
        min(iff(active_fh.field_id = 'customfield_11226', field_opt.field_option_name, null)) as does_the_fix_require_deployment,
        min(iff(active_fh.field_id = 'customfield_10310', field_opt.field_option_name, null)) as payroll_month,
        min(iff(active_fh.field_id = 'customfield_10903', field_opt.field_option_name, null)) as payroll_year,
        --gsc_project
        min(iff(active_fh.field_id in ('customfield_14013', 'customfield_14074'), field_opt.field_option_name, null)) as gsc_okr_type,
        min(iff(active_fh.field_id in ('customfield_14014', 'customfield_14076', 'customfield_14126'), active_fh.value, null)) as gsc_weekly_score,
        min(iff(active_fh.field_id in ('customfield_14015', 'customfield_14075', 'customfield_14127'), active_fh.value, null))
            as gsc_weekly_score_week,
        min(iff(active_fh.field_id = 'customfield_14084', field_opt.field_option_name, null)) as gsc_expense_decision,
        min(iff(active_fh.field_id = 'customfield_14078', active_fh.value, null)) as gsc_raised_by,
        min(iff(active_fh.field_id = 'customfield_12488', active_fh.value, null)) as gsc_country,
        min(iff(active_fh.field_id = 'customfield_14079', active_fh.value, null)) as gsc_channel_raised,
        min(iff(active_fh.field_id = 'customfield_14083', active_fh.value, null)) as gsc_link_to_slack,
        min(iff(active_fh.field_id = 'customfield_14080', active_fh.value, null)) as gsc_root_cause,
        min(iff(active_fh.field_id = 'customfield_14081', active_fh.value, null)) as gsc_team_to_action,
        min(iff(active_fh.field_id = 'customfield_14082', active_fh.value, null)) as gsc_status_of_the_request,
        min(iff(active_fh.field_id = 'customfield_12985', field_opt.field_option_name, null)) as gsc_request_is_related_to,
        min(iff(active_fh.field_id = 'customfield_12986', active_fh.value, null)) as gsc_volumes_to_be_processed,
        min(iff(active_fh.field_id = 'customfield_11343', active_fh.value, null)) as gsc_contract_id,
        min(iff(active_fh.field_id = 'customfield_14172', field_opt.field_option_name, null)) as gsc_peo_request_type,
        min(iff(active_fh.field_id = 'customfield_14173', field_opt.field_option_name, null)) as gsc_peo_case_chosen,
        min(iff(active_fh.field_id = 'customfield_14174', active_fh.value, null)) as gsc_peo_preferred_go_live_date,
        min(iff(active_fh.field_id = 'customfield_14400', active_fh.value, null)) as gsc_peo_prospect_confirmation_date,
        --GOISD ONB Internal Service Desk
        min(iff(active_fh.field_id in ('customfield_14092', 'customfield_14124'), active_fh.value, null)) as goisd_additional_score_1,
        min(iff(active_fh.field_id in ('customfield_14095', 'customfield_14125'), active_fh.value, null)) as goisd_additional_score_2,
        min(iff(active_fh.field_id = 'customfield_14025', active_fh.value, null)) as goisd_pto_start_date,
        min(iff(active_fh.field_id = 'customfield_14026', active_fh.value, null)) as goisd_pto_end_date,
        min(iff(active_fh.field_id = 'customfield_14028', active_fh.value, null)) as goisd_pto_days_requested,
        min(iff(active_fh.field_id = 'customfield_14027', field_opt.field_option_name, null)) as goisd_pto_category,
        --eor_compliance_project
        min(iff(active_fh.field_id = 'customfield_13790', field_opt.field_option_name, null)) as ec_legal_watch_team,
        min(iff(active_fh.field_id = 'customfield_13977', active_fh.value, null)) as ec_kt_due_date,
        min(iff(active_fh.field_id = 'customfield_13976', active_fh.value, null)) as ec_cfm_due_date,
        min(iff(active_fh.field_id = 'customfield_13974', active_fh.value, null)) as ec_prm_due_date,
        min(iff(active_fh.field_id = 'customfield_13975', active_fh.value, null)) as ec_legal_due_date,
        min(iff(active_fh.field_id = 'customfield_13973', active_fh.value, null)) as ec_hrx_due_date,
        min(iff(active_fh.field_id = 'customfield_13805', active_fh.value, null)) as ec_effective_date,
        min(iff(active_fh.field_id = 'customfield_13800', active_fh.value, null)) as ec_what_is_the_update,
        min(iff(active_fh.field_id = 'customfield_13803', active_fh.value, null)) as ec_what_should_we_do,
        min(iff(active_fh.field_id = 'customfield_13801', active_fh.value, null)) as ec_what_is_the_source,
        min(iff(active_fh.field_id = 'customfield_10496', active_fh.value, null)) as ec_checklist,
        min(iff(active_fh.field_id = 'customfield_13318', jira_user3.user_name, null)) as ec_legal_responsible,
        min(iff(active_fh.field_id = 'customfield_12524', jira_user3.user_name, null)) as ec_hrx_responsible,
        min(iff(active_fh.field_id = 'customfield_11189', jira_user3.user_name, null)) as ec_prm_responsible,
        min(iff(active_fh.field_id = 'customfield_11188', jira_user3.user_name, null)) as ec_cfm_responsible,
        min(iff(active_fh.field_id = 'customfield_13984', jira_user3.user_name, null)) as ec_kt_responsible,
        --other_projects
        min(iff(active_fh.field_id = 'customfield_10079', field_opt.field_option_name, null)) as bug_discovered_on, --name bug_discovery as bd
        --manual_redlines_ea_change_required as mrecr
        min(iff(active_fh.field_id = 'customfield_12411', field_opt.field_option_name, null)) as manual_redlines_ea_change_required,
        min(iff(active_fh.field_id = 'customfield_10316', field_opt.field_option_name, null)) as assigned_region_legal, --ticket_legal_region
        min(iff(active_fh.field_id = 'customfield_10808', field_opt.field_option_name, null)) as all_countries,
        min(iff(active_fh.field_id = 'customfield_10732', field_opt.field_option_name, null)) as is_customer_request,
        min(iff(active_fh.field_id = 'customfield_11154', field_opt.field_option_name, null)) as ea_redlines,
        min(iff(active_fh.field_id = 'customfield_10000' and active_fh.value != '{}', 1, null)) as has_code_changes,
        min(iff(active_fh.field_id = 'customfield_11048', field_opt.field_option_name, null)) as oshd_tier,
        min(iff(active_fh.field_id = 'customfield_11049', field_opt.field_option_name, null)) as product_team_owning_oshd_issue,
        min(iff(active_fh.field_id = 'customfield_10672', active_fh.value, null)) as oshd_cause,
        min(iff(active_fh.field_id = 'customfield_11136', active_fh.value, null)) as oshd_issue_sub_category,
        min(iff(active_fh.field_id = 'customfield_11053', active_fh.value, null)) as oshd_notes,
        min(iff(active_fh.field_id = 'customfield_12657', field_opt.field_option_name, null)) as sop_team,
        min(iff(active_fh.field_id = 'customfield_12656', field_opt.field_option_name, null)) as sop_escalate_to,
        min(iff(active_fh.field_id = 'customfield_12469', field_opt.field_option_name, null)) as is_this_for_eor_or_gp,
        min(iff(active_fh.field_id = 'customfield_10485', field_opt.field_option_name, null)) as oshd_team_handling,
        min(iff(active_fh.field_id = 'customfield_10172', active_fh.value, null)) as client_name_requester, --cnr.value as client_name_requester,
        min(iff(active_fh.field_id = 'customfield_10015', active_fh.value, null)) as ticket_start_date,
        min(iff(active_fh.field_id = 'customfield_10393', active_fh.value, null)) as impact_field,
        min(iff(active_fh.field_id = 'customfield_10391', active_fh.value, null)) as target_kpi,
        min(iff(active_fh.field_id = 'customfield_10390', field_opt.field_option_name, null)) as ticket_size,
        min(iff(active_fh.field_id = 'customfield_14405', field_opt.field_option_name, null)) as require_msa_negotiated_in_ms_word,
        --legal_request_type
        min(iff(active_fh.field_id in ('customfield_10203', 'customfield_10412'), field_opt.field_option_name, null)) as legal_request_type,
        min(iff(active_fh.field_id = 'customfield_10413', field_opt.field_option_name, null)) as incorrectly_requested, --incorrectly_requested
        min(iff(active_fh.field_id = 'customfield_10411', field_opt.field_option_name, null)) as corresponding_type_of_this_request,
        min(
            iff(
                active_fh.field_id = 'customfield_10411' and field_opt.field_option_name not in ('Common', 'Gap', 'Complex', 'Incorrectly Requested'),
                field_opt.field_option_name,
                null
            )
        ) as oshd_gap_type,
        min(iff(active_fh.field_id = 'customfield_10437' and field_opt.field_option_name = 'Bug', true, null)) as oshd_is_bug,
        min(iff(active_fh.field_id = 'customfield_10416', field_opt.field_option_name, null)) as team_owning_the_request,
        min(iff(active_fh.field_id = 'customfield_10645', active_fh.value, null)) as admin_link_to_the_profile,
        min(iff(active_fh.field_id = 'customfield_10645', split_part(split_part(active_fh.value, 'users/', 2), '/', 1), null)) as vitally_id,
        min(iff(active_fh.field_id = 'customfield_10010', active_fh.value, null)) as oshd_request_type2, --oshd_request_type2
        min(iff(active_fh.field_id = 'customfield_10685', substring(field_opt.field_option_name, -3, 3), null)) as withdrawal_currency,
        min(iff(active_fh.field_id = 'customfield_10627', field_opt.field_option_name, null)) as eor_main_category,
        min(iff(active_fh.field_id = 'customfield_10702', field_opt.field_option_name, null)) as what_is_lacking_escalation_reason,
        min(iff(active_fh.field_id = 'customfield_10702', jira_user.user_name, null)) as what_is_lacking_author_name,
        min(iff(active_fh.field_id = 'customfield_10736', field_opt.field_option_name, null)) as what_type_of_access_is_required,
        min(iff(active_fh.field_id = 'customfield_10736', jira_user.user_name, null)) as what_type_of_access_is_required_author_name,
        min(iff(active_fh.field_id = 'customfield_10910', field_opt.field_option_name, null)) as reasons_for_handover,
        min(iff(active_fh.field_id = 'customfield_10910', jira_user.user_name, null)) as reasons_for_handover_author_name,
        min(iff(active_fh.field_id = 'customfield_10213', active_fh.value, null)) as contractor_name,
        min(iff(active_fh.field_id = 'customfield_10745', active_fh.value, null)) as amount_to_be_refunded,
        min(iff(active_fh.field_id = 'customfield_11249', active_fh.value, null)) as organization_id,
        min(iff(active_fh.field_id = 'customfield_10384', active_fh.value, null)) as contract_oid,
        min(iff(active_fh.field_id = 'customfield_10678', active_fh.value, null)) as admin_contract_link,
        min(iff(active_fh.field_id = 'customfield_11253', field_opt.field_option_name, null)) as customer_tier,
        min(iff(active_fh.field_id = 'customfield_10410', field_opt.field_option_name, null)) as product_line_assignment, --product_line_assignment
        min(iff(active_fh.field_id = 'customfield_10835', field_opt.field_option_name, null)) as was_this_false_alarm,
        min(iff(active_fh.field_id = 'customfield_12384', field_opt.field_option_name, null)) as components_health,
        min(iff(active_fh.field_id = 'customfield_12452', field_opt.field_option_name, null)) as des_figma_status,
        min(iff(active_fh.field_id = 'customfield_12453', field_opt.field_option_name, null)) as des_deel_ui_status,
        min(iff(active_fh.field_id = 'customfield_12454', field_opt.field_option_name, null)) as des_documentation_status,
        min(iff(active_fh.field_id = 'customfield_11145', field_opt.field_option_name, null)) as escalation_onhold_on_other_team,
        min(iff(active_fh.field_id = 'customfield_11025', field_opt.field_option_name, null)) as onhold_on_other_team,
        min(iff(active_fh.field_id = 'customfield_10026', active_fh.value, null)) as story_points, -- changed join order tbc
        min(iff(active_fh.field_id = 'customfield_10080', field_opt.field_option_name, null)) as issue_category, -- changed join order tbc
        min(
            iff(
                active_fh.field_id = 'customfield_10136' and active_fh.value ilike '%@%' and trim(active_fh.value) not like '% %',
                trim(lower(active_fh.value)),
                null
            )
        )
            as contractor_email1,
        min(
            iff(
                active_fh.field_id = 'customfield_10197' and active_fh.value ilike '%@%' and trim(active_fh.value) not like '% %',
                trim(lower(active_fh.value)),
                null
            )
        )
            as contractor_email2,
        max(case
            when active_fh.field_id = 'customfield_10459' and field_opt.field_option_name ilike '%jpm%' then 'jpmorgan'
            when active_fh.field_id = 'customfield_10459' and field_opt.field_option_name = 'Bank Transfer (SWIFT / Local Bank)' then 'bts'
            when
                active_fh.field_id = 'customfield_10459'
                and field_opt.field_option_name not ilike '%jpm%'
                and field_opt.field_option_name != 'Bank Transfer (SWIFT / Local Bank)'
                then lower(field_opt.field_option_name)
        end) as withdrawal_provider,
        min(iff(active_fh.field_id = 'customfield_10879', zd_user2.name, null)) as zd_escalator,
        min(iff(active_fh.field_id = 'customfield_10879', zd_user2.support_team_lead, null)) as zd_escalator_team,
        min(iff(active_fh.field_id = 'customfield_10879', zd_user2.pod_affiliation, null)) as zd_escalator_pod,
        min(iff(active_fh.field_id = 'customfield_10879', zd_user2.user_age, null)) as zd_escalator_age,
        min(iff(active_fh.field_id = 'customfield_10023', active_fh.value, null)) as sla_target_end,
        min(iff(active_fh.field_id in ('customfield_10011', 'customfield_10014'), active_fh.value, null)) as epic_value,
        min(iff(active_fh.field_id in ('customfield_10652', 'customfield_11055'), field_opt.field_option_name, null))
            as fincrime_type_of_review_requested,
        min(iff(active_fh.field_id = 'customfield_11167', field_opt.field_option_name, null)) as fincrime_type_of_fraud_incident,
        min(
            iff(
                active_fh.field_id in ('customfield_10403', 'customfield_10405') and field_opt.field_option_name is not null,
                field_opt.field_option_name,
                null
            )
        )
            as decline_reason,
        min(
            iff(
                active_fh.field_id in ('customfield_10494', 'customfield_10808') and field_opt.field_option_name is not null,
                field_opt.field_option_name,
                null
            )
        )
            as employment_country,
        min(iff(active_fh.field_id = 'customfield_10667', field_opt.field_option_name, null)) as fincrime_accounts_count,
        min(iff(active_fh.field_id = 'customfield_10167', active_fh.value, null)) as oshd_country,
        min(iff(active_fh.field_id = 'customfield_11306', field_opt.field_option_name, null)) as customer_size,
        min(iff(active_fh.field_id = 'customfield_13780', field_opt.field_option_name, null)) as ec_team,
        min(iff(active_fh.field_id = 'customfield_10429', field_opt.field_option_name, null)) as is_oshd_request_related_to_zd_ticket,
        min(iff(active_fh.field_id = 'customfield_13819', field_opt.field_option_name, null)) as is_oshd_related_to_gp_onboarding_hris,
        min(iff(active_fh.field_id = 'customfield_13923', field_opt.field_option_name, null)) as oshd_select_type_of_ticket,
        min(iff(active_fh.field_id = 'timespent', active_fh.value, null)) as timespent_on_ticket,
        min(iff(active_fh.field_id = 'customfield_14193', field_opt.field_option_name, null)) as issue_urgency,
        min(iff(active_fh.field_id = 'customfield_14292', field_opt.field_option_name, null)) as is_platform_generated,
        min(iff(active_fh.field_id = 'customfield_12435', field_opt.field_option_name, null)) as oshd_zendesk_root_cause,
        min(iff(active_fh.field_id = 'customfield_13734', field_opt.field_option_name, null)) as cohd_region,
        min(iff(active_fh.field_id = 'customfield_14438', field_opt.field_option_name, null)) as manual_long_process_category




    from
        active_issue_field_history as active_fh
        left join field_option as field_opt
            on field_opt.id::string = active_fh.value::string
        left join jira_user as jira_user
            on active_fh.author_id = jira_user.id
        left join jira_user as jira_user3
            on active_fh.value = jira_user3.id
        left join {{ ref('stg_zendesk_support_deel__users') }} as zd_user2
            on zd_user2.user_id::string = active_fh.value::string
    where
        ---OSHD_SubCategory
        active_fh.field_id in {{ custom_field_id_list }}
        and active_fh.value is not null
    group by 1
),

active_issue_multiselect_history_fields as ( --retrieve all active_issue_multiselect_history fields
    select
        active_imh.issue_id,
        --go_to_market_project2
        array_agg(iff(active_imh.field_id = 'customfield_10895', field_opt.field_option_name, null)) as release_type,
        array_agg(iff(active_imh.field_id = 'customfield_10927', field_opt.field_option_name, null)) as stakeholders,
        listagg(iff(active_imh.field_id = 'customfield_13878', field_opt.field_option_name, null), ', ')
            as flag_if_any_of_the_following_apply_to_your_release,
        listagg(iff(active_imh.field_id = 'customfield_13868', field_opt.field_option_name, null), ', ') as gtm_who_is_impacted,
        --global_mobility_project
        array_agg(iff(active_imh.field_id = 'customfield_12981', field_opt.field_option_name, null)) as gm_visa_type_array,
        --risk_reporting_project
        --cxaa_project
        --product_feedback_project
        min(iff(active_imh.field_id = 'customfield_12729', active_imh.value, null)) as pf_product_category,
        min(iff(active_imh.field_id = 'customfield_14008', active_imh.value, null)) as pf_product_category_per_pm,
        min(iff(active_imh.field_id = 'customfield_14009', active_imh.value, null)) as pf_product_subcategory_per_pm,
        --ops_feedback_project
        min(iff(active_imh.field_id = 'customfield_14540', field_opt.field_option_name, null)) as opsf_has_deel_credits_applied,
        --payroll_service_desk
        array_to_string(array_agg(iff(active_imh.field_id = 'customfield_12981', field_opt.field_option_name, null)), ', ')
            as psd_quality_label_reason,
        --eor_compliance_project
        listagg(iff(active_imh.field_id = 'customfield_13802', field_opt.field_option_name, null), ', ') as ec_product_line_affected,
        --data_team_project
        min(iff(active_imh.field_id = 'customfield_14114', active_imh.value, null)) as data_stakeholder_team,
        min(iff(active_imh.field_id = 'customfield_14115', active_imh.value, null)) as data_action_taken,
        --other_projects
        listagg(iff(active_imh.field_id in ('customfield_10919', 'customfield_10920'), field_opt.field_option_name, null), ', ')
            as all_countries_multiselect,
        --OSHD/COHD using multiselect instead of regular logic
        min(iff(active_imh.field_id in {{ oshd_subcategory_field_id_list }}, field_opt.field_option_name, null)) as oshd_subcategory

    from
        active_issue_multiselect_history as active_imh
        left join field_option as field_opt
            on field_opt.id::string = active_imh.value::string
    where
        active_imh.field_id in (
            'customfield_10895', 'customfield_10927', 'customfield_13878', 'customfield_13868',--go_to_market_project2
            'customfield_12541',--global_mobility_project
            'customfield_12729', 'customfield_14008', 'customfield_14009', --product_feedback_project
            'customfield_14540', --ops_feedback_project
            'customfield_12981',--payroll_service_desk
            'customfield_13802',--eor_compliance
            'customfield_14114', 'customfield_14115', -- date_team_project
            'customfield_10919', 'customfield_10920'
        )
        or active_imh.field_id in {{ oshd_subcategory_field_id_list }}
    group by 1
),

issue_field_history_fields as ( --retrieve all issue_field_history fields
    select
        active_fh.issue_id,
        min(iff(active_fh.field_id = 'assignee', active_fh.field_updated_at, null)) as first_assigned_at,
        min(iff(active_fh.field_id = 'customfield_11025' and field_opt.field_option_name = '3rd Party', true, null)) as was_ever_onhold_on_3rd_party

    from
        issue_field_history as active_fh
        left join field_option as field_opt
            on field_opt.id::string = active_fh.value::string
    where
        active_fh.field_id in ('assignee', 'customfield_11025')
        and active_fh.value is not null
    group by 1
),

int_jira_changelogs_fields as (--retrieve all int_jira_changelogs fields
    select
        ijc_fields.issue_id,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update_order_asc = 2, ijc_fields.field_updated_at, null))
            as first_status_update_at,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update_order_asc = 2, ijc_fields.status_update, null)) as first_status_update,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update_order_asc = 2, ijc_fields.user_name, null))
            as first_status_updated_by_user,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update_order_desc = 1, ijc_fields.user_name, null))
            as last_status_updated_by_user,
        min(iff(ijc_fields.field_name = 'Status' and lower(ijc_fields.status_update) != 'to do', ijc_fields.field_updated_at, null))
            as custom_mobility_status_start_at,
        max(iff(ijc_fields.status_update in ('Done', 'Closed', 'Released', 'Resolved'), ijc_fields.field_updated_at, null))
            as custom_mobility_status_done_at,
        min(
            iff(
                ijc_fields.field_name = 'Escalated to' and ijc_fields.update_is_active = 'TRUE' and ijc_fields.field_option_name is not null,
                ijc_fields.field_option_name,
                null
            )
        ) as escalated_to,
        min(iff(ijc_fields.field_name = 'High Value' and ijc_fields.field_option_name is not null, ijc_fields.field_option_name, null)) as high_value,
        min(
            iff(
                ijc_fields.field_name = 'Main-category - Payments'
                and ijc_fields.update_is_active = 'TRUE'
                and ijc_fields.field_option_name is not null,
                ijc_fields.field_option_name,
                null
            )
        ) as main_category__payments,
        min(
            iff(
                ijc_fields.field_name = 'Team Handling' and ijc_fields.update_is_active = 'TRUE' and ijc_fields.field_option_name is not null,
                ijc_fields.field_option_name,
                null
            )
        ) as team_handling,
        min(
            iff(
                ijc_fields.field_name = 'Team  Handling' and ijc_fields.update_is_active = 'TRUE' and ijc_fields.field_option_name is not null,
                ijc_fields.field_option_name,
                null
            )
        ) as team__handling,
        min(
            iff(
                ijc_fields.field_name = 'Team Handling' and ijc_fields.update_is_active = 'TRUE' and ijc_fields.field_option_name is not null,
                ijc_fields.field_option_name,
                null
            )
        ) as team_handling_last_update_at,
        min(
            iff(
                ijc_fields.field_name = 'Team  Handling' and ijc_fields.update_is_active = 'TRUE' and ijc_fields.field_option_name is not null,
                ijc_fields.field_option_name,
                null
            )
        ) as team__handling_last_update_at,
        count(distinct iff(ijc_fields.field_name = 'Assignee' and ijc_fields.field_value_updated is not null, ijc_fields.field_value_updated, null))
            as number_of_assignees,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update = 'Escalated', ijc_fields.status_update, null))
            as escalated_status_update,
        min(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update = 'Escalated', ijc_fields.field_updated_at, null))
            as escalated_status_update_at,
        max(ijc_fields.field_updated_at) as last_field_update_date,
        max(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update ilike 'reopened', ijc_fields.field_updated_at, null)) as last_reopening,
        sum(iff(ijc_fields.field_name = 'Status' and ijc_fields.status_update ilike 'reopened', 1, null)) as times_reopened,
        min(iff(ijc_fields.status_update = 'Enquiry', true, null)) as was_ever_on_3rd_party_enquiry_status,
        min(iff(ijc_fields.field_name = 'Release date GTM', ijc_fields.field_value_updated, null))::date as first_release_date,
        sum(iff(ijc_fields.field_name = 'Due date' and ijc_fields.field_value_updated is not null, 1, null)) as pf_times_duedate_updated

    from
        int_jira_changelogs as ijc_fields
    group by 1
),

linked_issues_fields as (--retrieve all issue_link fields
    select
        issue_link.issue_id,
        min(aifhf.financial_implications) as caused_by_issue_financial_implications,
        array_agg(iff(issue_link.relationship = 'is caused by', issue_link.related_issue_id, null)) as caused_by_issue_ids,
        array_agg(iff(issue_link.relationship = 'is caused by', issues_p.issue_key, null)) as caused_by_issue_keys,
        array_agg(iff(issue_link.relationship = 'is caused by', issues_p.status_name, null)) as caused_by_issue_statuses,
        count(iff(issues_p.project_key = 'HOESD', 1, null)) as count_linked_hoesd_issues,
        count_linked_hoesd_issues > 0 as has_linked_hoesd_issues,
        count(iff(issues_p.project_key = 'DR', 1, null)) as count_linked_dr_issues,
        count_linked_dr_issues > 0 as has_linked_dr_issues
    from
        issue_link as issue_link
        left join active_issue_field_history_fields as aifhf
            on issue_link.related_issue_id = aifhf.issue_id
        left join issues_preliminary as issues_p
            on issue_link.related_issue_id = issues_p.issue_id
    group by 1
),

parent_child_issues_fields as (--retrieve all aggregations by parent_id
    select
        issues.parent_id,
        count(issues.issue_id) as ct_child_issues,
        count(case when issues.status_name in ('Closed', 'Ready to Deploy', 'Done') then issues.issue_id end) as ct_closed_child_issues,
        min(ijc_fields.custom_mobility_status_start_at) as epic_child_earliest_start_date,
        max(ijc_fields.custom_mobility_status_done_at) as epic_child_latest_end_date

    from
        issues_preliminary as issues
        left join int_jira_changelogs_fields as ijc_fields
            on issues.issue_id = ijc_fields.issue_id
    group by 1
),

epics_fields as (--retrieve all Epics info by epic_key/child&parent
    select
        issues0.issue_id as epic_issue_id,
        source_epic.epic_name,
        source_epic.epic_key,
        try_cast(aifhf.epic_value as integer) as epic_value,
        source_epic1.epic_issue_id as epic_value_issue_id,
        source_epic1.epic_key as epic_value_key,
        source_epic1.epic_name as epic_value_name,
        issues4.issue_id as epic_issue_id2,
        issues4.key as epic_key2,
        coalesce(issues.issue_id, issues2.issue_id, issues3.issue_id, issues4.issue_id) as top_epic_issue_id,
        coalesce(issues.key, issues2.key, issues3.key, issues4.key) as top_epic_key,
        issues4.summary as epic_parent_id_summary,
        source_epic2.name as epic_parent1_epic_name,
        ijc_fields.high_value

    from
        issue as issues0
        left join source_epic as source_epic
            on issues0.key = source_epic.epic_key
        left join active_issue_field_history_fields as aifhf
            on issues0.issue_id = aifhf.issue_id
        left join source_epic as source_epic1
            on aifhf.epic_value::string = source_epic1.epic_issue_id::string
        left join issue as issues4
            on
                issues0.parent_id = issues4.issue_id
                and issues0.parent_id is not null
        left join issue as issues3
            on
                issues4.parent_id = issues3.issue_id
                and issues4.parent_id is not null
        left join issue as issues2
            on
                issues3.parent_id = issues2.issue_id
                and issues3.parent_id is not null
        left join issue as issues
            on
                issues2.parent_id = issues.issue_id
                and issues2.parent_id is not null
        left join source_epic as source_epic2
            on source_epic2.epic_key = coalesce(issues.key, issues2.key, issues3.key, issues4.key)
        left join int_jira_changelogs_fields as ijc_fields
            on ijc_fields.issue_id = coalesce(try_cast(aifhf.epic_value as integer), issues4.issue_id, source_epic.epic_issue_id)
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14
),

last_comment as (--retrieve Comments aggregated info
    select
        comments.issue_id,
        max(comments.updated) as last_comment_date
    from comment as comments
    group by 1
),

sla_starting_timer as (--retrieve SLA info
    select
        issues.issue_id,
        coalesce(ijc_fields.last_reopening, issues.created_at) as sla_starting_timer,
        iff(
            datediff('day', coalesce(ijc_fields.last_reopening, issues.created_at), current_date()) > 30,
            ' 30 days +',
            to_char(coalesce(ijc_fields.last_reopening, issues.created_at), 'yyyy-mm-dd')
        ) as sla_starting_timer_category
    from
        issues_preliminary as issues
        left join int_jira_changelogs_fields as ijc_fields
            on issues.issue_id = ijc_fields.issue_id
),

first_response_time as (--retrieve aggregated custom FRT/comments after SLA was triggered
    select
        issues.issue_id,
        issues.sla_starting_timer,
        min(comments.created) as first_response_time,
        count(comments.id) as number_of_comments
    from
        sla_starting_timer as issues
        left join comment as comments
            on issues.issue_id = comments.issue_id
    where
        issues.sla_starting_timer < comments.created
    group by 1, 2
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
        min(iff(multi2.value = 'TPT_Breached', multi2.time, null)) as tpt_breached_at,
        min(iff(multi2.value = 'Pending_Requestor_Breached', multi2.time, null)) as pending_requestor_breached_at,
        min(iff(multi2.value = 'l3-sla-breached', multi2.time, null)) as l3_breached_at,
        min(iff(multi2.field_id = 'customfield_10020' and multi2.value is not null, multi2.time, null)) as first_sprint_added_time

    from
        issue_multiselect_history as multi2
    group by 1
),

final as ( -- final to combine all CTEs
    select
        ilspr.issue_id,
        ilspr.created_at,
        ilspr.issue_key,
        ilspr.issue_summary,
        ilspr.issue_description,
        ilspr.resolution,
        ilspr.resolved_at,
        ilspr.due_date,
        ilspr.project_key,
        ilspr.project_name,
        ilspr.project_category,
        ilspr.assignee_name,
        ilspr.assignee_email,
        ilspr.lead_name,
        ilspr.reporter_id,
        ilspr.reporter_name,
        ilspr.reporter_email,
        ilspr.user_group_dev,
        ilspr.priority,
        ilspr.priority_order,
        ilspr.status_category,
        ilspr.status_name,
        ilspr.issue_type,
        ilspr.parent_id,
        ilspr.reporter_groups,
        ilspr.form_name,
        ilspr.is_reporter_employee_experience,
        iff(datediff('day', ilspr.created_at, current_date()) > 30, ' 30 days +', to_char(ilspr.created_at, 'yyyy-mm-dd')) as created_date_category,
        iff(ilspr.resolved_at is null, timestampdiff(day, ilspr.created_at, current_date()), null) as days_open,
        datediff('hours', ilspr.created_at, ilspr.resolved_at) as hours_to_resolution,
        datediff('day', ilspr.created_at, ilspr.resolved_at) as days_to_resolution,

        ---OSHD_subcategory & SOP fields
        coalesce(aifhf.oshd_subcategory, aimfhf.oshd_subcategory) as oshd_subcategory,
        aifhf.oshd_subcategory_2,
        aifhf.issue_domain,
        aifhf.l2_and_l3_main_or_sub_category,
        ---go_to_market_project
        ijc_fields.first_release_date,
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
        iff(aimfhf.flag_if_any_of_the_following_apply_to_your_release = '', null, aimfhf.flag_if_any_of_the_following_apply_to_your_release)
            as flag_if_any_of_the_following_apply_to_your_release,
        iff(aimfhf.gtm_who_is_impacted = '', null, aimfhf.gtm_who_is_impacted) as gtm_who_is_impacted,
        aifhf.gtm_product_sla_compliance,
        aifhf.gtm_product_governance_compliance,
        aifhf.gtm_product_governance_epic_delays,
        aifhf.gtm_product_governance_closed_tickets,
        aifhf.gtm_stakeholder_governance_closed_tickets,
        aifhf.gtm_successful_compliance,
        aifhf.gtm_ticket_type,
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
        aifhf.gtm_release_friendly_name,
        try_to_date(aifhf.gtm_comms_date_1) as gtm_comms_date_1,
        try_to_date(aifhf.gtm_comms_date_2) as gtm_comms_date_2,
        try_to_date(aifhf.gtm_comms_date_3) as gtm_comms_date_3,
        try_to_date(aifhf.gtm_comms_date_4) as gtm_comms_date_4,
        try_to_date(aifhf.gtm_comms_date_5) as gtm_comms_date_5,
        iff(aifhf.gtm_release_require_comms_to_be_sent = 'Yes', true, null) as gtm_release_require_comms_to_be_sent,
        aifhf.gtm_comms_notes,
        iff(aifhf.gtm_release_caused_by_compliance_reason = 'Yes', true, null) as gtm_release_caused_by_compliance_reason,
        aifhf.gtm_compliance_related_details,
        aifhf.gtm_release_impact_scale,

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
        aifhf.global_mobility_work_reason,
        aifhf.global_mobility_ticket_category,
        aifhf.global_mobility_team,
        aifhf.global_mobility_environment,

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
        aifhf.rr_score_accuracy,
        aifhf.rr_quality_of_context,

        --automation_project
        aifhf.cxaa_request_type,
        aifhf.cxaa_root_cause,
        aifhf.cxaa_root_cause_comment,
        aifhf.cxaa_system,
        coalesce(
            aifhf.cxaa_system_ai_subcategory, aifhf.cxaa_system_jira_subcategory, aifhf.cxaa_system_slack_subcategory,
            aifhf.cxaa_system_zapier_subcategory, aifhf.cxaa_system_zendesk_subcategory
        ) as cxaa_system_subcategory,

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
        aifhf.pf_closed_lost_deal_link,
        aifhf.pf_product_roadmap_candidate_for,
        aimfhf.pf_product_category,
        aimfhf.pf_product_category_per_pm,
        aimfhf.pf_product_subcategory_per_pm,
        ijc_fields.pf_times_duedate_updated,

        --product_customer_interview_project
        aifhf.pci_interview_type,
        aifhf.pci_product_vertical,
        aifhf.pci_product_team_list,
        aifhf.pci_interview_insights,
        try_to_date(aifhf.pci_interview_date) as pci_interview_date,
        aifhf.pci_interview_recording_link,
        aifhf.pci_interview_outcome,
        aifhf.pci_client_name,
        aifhf.pci_worker_id,
        aifhf.pci_worker_name,
        aifhf.pci_comment1,
        aifhf.pci_comment2,
        aifhf.pci_comment3,
        aifhf.pci_comment4,
        aifhf.pci_comment5,
        aifhf.pci_url5,
        aifhf.pci_url4,
        aifhf.pci_url3,
        aifhf.pci_url2,
        aifhf.pci_url1,

        --ops_feedback_project
        aifhf.opsf_business_unit,
        aifhf.opsf_churn_risk_score,
        aifhf.opsf_type_of_issue,
        aifhf.opsf_issue_manager,
        aifhf.opsf_issue_owner,
        aifhf.opsf_program,
        aifhf.opsf_client_name,
        aifhf.opsf_customer_email,
        aifhf.opsf_client_segment,
        aifhf.opsf_issue_category,
        aifhf.opsf_arr,
        try_to_number(aifhf.opsf_org_id) as opsf_org_id,
        aifhf.opsf_admin_org_link,
        aifhf.opsf_account_owner_manager,
        aifhf.opsf_vitally_note_link,
        aifhf.opsf_escalation_outcome,
        aifhf.opsf_employee_full_name,
        aifhf.opsf_driver,
        aifhf.opsf_simplesat_id,
        aifhf.opsf_simplesat_survey_id,
        aimfhf.opsf_has_deel_credits_applied,
        aifhf.opsf_deel_credits_amount,
        --ops_feedback_project --NPS
        aifhf.opsf_nps_issue_type,
        coalesce(aifhf.opsf_nps_score, aifhf.opsf_nps_rating) as opsf_nps_score,
        aifhf.opsf_nps_status,
        aifhf.opsf_nps_user_comment,
        aifhf.opsf_nps_user_turned_promoter,
        left(aifhf.is_opsf_nps_ai_response_related_to_phone_support, 1) as is_opsf_nps_ai_response_related_to_phone_support,
        aifhf.opsf_nps_first_call_result,
        aifhf.opsf_nps_first_email_result,
        aifhf.opsf_nps_second_call_result,
        --ops_feedback_project -- Support Fast Lane
        aifhf.opsf_support_fast_lane_type,
        aifhf.opsf_support_fast_lane_reason,
        aifhf.opsf_support_fast_lane_request_type,
        aifhf.opsf_support_fast_lane_link,
        aifhf.opsf_support_fast_lane_customer_email,
        aifhf.opsf_support_fast_lane_awaiting_action_from,
        aifhf.opsf_support_fast_lane_decline_reason,
        aifhf.opsf_case_summary,
        aifhf.opsf_support_fast_lane_what_went_wrong,
        aifhf.opsf_support_fast_lane_rc_contributor,
        --ops_feedback_project -- GTM Fast Lane
        aifhf.opsf_gtm_fast_lane_customer_type,
        aifhf.opsf_gtm_fast_lane_question_topic,
        aifhf.opsf_gtm_fast_lane_salesforce_stage,
        --ops_feedback_project -- Company Trust
        aifhf.opsf_company_trust_status_category,
        try_to_date(aifhf.opsf_company_trust_customer_joined_date) as opsf_company_trust_customer_joined_date,
        aifhf.opsf_company_trust_escalation_topic,
        aifhf.opsf_company_trust_severity,
        aifhf.opsf_company_trust_rating,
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
        --gsc_project
        aifhf.gsc_okr_type,
        trim(aifhf.gsc_weekly_score, '%') as gsc_weekly_score,
        try_to_date(aifhf.gsc_weekly_score_week) as gsc_weekly_score_week,
        aifhf.gsc_expense_decision,
        aifhf.gsc_raised_by,
        aifhf.gsc_country,
        aifhf.gsc_channel_raised,
        aifhf.gsc_link_to_slack,
        aifhf.gsc_root_cause,
        aifhf.gsc_team_to_action,
        aifhf.gsc_status_of_the_request,
        aifhf.gsc_request_is_related_to,
        aifhf.gsc_volumes_to_be_processed,
        aifhf.gsc_contract_id,
        aifhf.gsc_peo_request_type,
        aifhf.gsc_peo_case_chosen,
        try_to_date(aifhf.gsc_peo_preferred_go_live_date) as gsc_peo_preferred_go_live_date,
        try_to_date(aifhf.gsc_peo_prospect_confirmation_date) as gsc_peo_prospect_confirmation_date,
        --GOISD_project
        trim(aifhf.goisd_additional_score_1, '%') as goisd_additional_score_1,
        trim(aifhf.goisd_additional_score_2, '%') as goisd_additional_score_2,
        aifhf.goisd_pto_start_date,
        aifhf.goisd_pto_end_date,
        aifhf.goisd_pto_days_requested,
        aifhf.goisd_pto_category,
        --eor_compliance_project
        aifhf.ec_legal_watch_team,
        aifhf.ec_kt_due_date,
        aifhf.ec_cfm_due_date,
        aifhf.ec_prm_due_date,
        aifhf.ec_legal_due_date,
        aifhf.ec_hrx_due_date,
        aifhf.ec_effective_date,
        aifhf.ec_what_is_the_update,
        aifhf.ec_what_should_we_do,
        aifhf.ec_what_is_the_source,
        aifhf.ec_checklist,
        aifhf.ec_legal_responsible,
        aifhf.ec_hrx_responsible,
        aifhf.ec_prm_responsible,
        aifhf.ec_cfm_responsible,
        aifhf.ec_kt_responsible,
        iff(aimfhf.ec_product_line_affected = '', null, aimfhf.ec_product_line_affected) as ec_product_line_affected,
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
        iff(aifhf.require_msa_negotiated_in_ms_word = 'Yes', true, false) as is_msa_negotiated_in_ms_word_required,
        case
            when
                coalesce(aifhf.legal_request_type, left(ilspr.issue_summary, (charindex(' - ', ilspr.issue_summary)) - 1)) in (
                    'Employment Agreements', 'Employment Agreements redlines'
                )
                then 'Employment Agreements'
            when
                coalesce(aifhf.legal_request_type, left(ilspr.issue_summary, (charindex(' - ', ilspr.issue_summary)) - 1)) in (
                    'Master Service Agreements (MSA)', 'MSA Redlines'
                )
                then 'Master Service Agreements (MSA)'
            when
                coalesce(aifhf.legal_request_type, left(ilspr.issue_summary, (charindex(' - ', ilspr.issue_summary)) - 1)) in (
                    'Contractor Agreements',
                    'Commercial Agreements',
                    'GDPR, Privacy and Compliance',
                    'Immigration and Mobility',
                    'Recruitment Agency Contracts',
                    'Other'
                )
                then aifhf.legal_request_type
            else ilspr.issue_type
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
        substring(
            regexp_substr(aifhf.admin_contract_link, 'https://admin.deel.network/contracts\\W+\\w+'), len('https://admin.deel.network/contracts/') + 1
        ) as contract_oid,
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
        coalesce(aifhf.story_points, 1) as story_points,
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
        iff(aifhf.is_platform_generated = 'True', true, null) as is_platform_generated,
        aifhf.oshd_zendesk_root_cause,
        aifhf.cohd_region,

        -----data_team_project
        aimfhf.data_action_taken,
        aimfhf.data_stakeholder_team,
        aifhf.timespent_on_ticket,

        -----GPKTLO_project
        aifhf.issue_urgency,

        ---Other projects multiselect
        aimfhf.all_countries_multiselect,

        -----issue_field_history_fields
        ifhfds.first_assigned_at,
        ifhfds.was_ever_onhold_on_3rd_party,

        -----int_jira_changelogs_fields
        ijc_fields.escalated_status_update as was_escalated,
        ijc_fields.escalated_status_update_at as was_escalated_at,
        ijc_fields.times_reopened,
        ijc_fields.was_ever_on_3rd_party_enquiry_status,
        ijc_fields.last_field_update_date,
        coalesce(ijc_fields.number_of_assignees, 0) as number_of_assignees,
        iff(ijc_fields.team_handling in ('DEV', 'Infra', 'Admin Team'), 'DEV', ijc_fields.team_handling) as team_handling,
        coalesce(ijc_fields.high_value, epic_fs.high_value) as high_value,
        ijc_fields.escalated_to,
        ijc_fields.first_status_update_at,
        ijc_fields.first_status_update,
        ijc_fields.first_status_updated_by_user,
        ijc_fields.last_status_updated_by_user,
        mebti.first_sprint_added_time,

        --Others
        active_labels.labels_array,
        iff(active_labels.labels_array::text ilike '%escalated-l3%', true, false) as is_l3_escalated,
        iff(active_labels.labels_array::text ilike '%escalated-engineering%', true, null) as label_was_escalated_to_engineering,
        iff(active_labels.labels_array::text ilike '%escalated-fintech-ops%', true, null) as label_was_escalated_to_fintechops,
        iff(active_labels.labels_array::text ilike '%escalated-tech-ops%', true, null) as label_was_escalated_to_techops,
        iff(active_labels.labels_array::text ilike '%Declined%', true, null) as label_was_declined,
        iff(active_labels.labels_array::text ilike '%re-opened%', true, null) as label_was_reopened,

        linked_if.caused_by_issue_financial_implications,
        iff(linked_if.caused_by_issue_ids = [], null, linked_if.caused_by_issue_ids) as caused_by_issue_ids,
        iff(linked_if.caused_by_issue_keys = [], null, linked_if.caused_by_issue_keys) as caused_by_issue_keys,
        iff(linked_if.caused_by_issue_statuses = [], null, linked_if.caused_by_issue_statuses) as caused_by_issue_statuses,
        linked_if.count_linked_hoesd_issues,
        linked_if.has_linked_hoesd_issues,
        linked_if.has_linked_dr_issues,
        pcifs.ct_child_issues,
        pcifs.ct_closed_child_issues,
        pcifs.epic_child_earliest_start_date,
        pcifs.epic_child_latest_end_date,
        slast.sla_starting_timer,
        slast.sla_starting_timer_category,
        frtime.first_response_time,
        coalesce(frtime.number_of_comments, 0) as number_of_comments,
        last_comment.last_comment_date,
        mebti.tpt_breached_at,
        mebti.pending_requestor_breached_at,
        mebti.l3_breached_at,
        case
            when ilspr.issue_type = 'Epic' and epic_fs.epic_name is null then ilspr.issue_summary
            when epic_fs.epic_name is null and epic_fs.epic_value_name is null then epic_fs.epic_parent_id_summary
            when epic_fs.epic_name is null then epic_fs.epic_value_name
            else epic_fs.epic_name
        end as epic_name,
        coalesce(epic_fs.epic_value, epic_fs.epic_issue_id2, epic_fs.epic_value_issue_id) as epic_issue_id,
        iff(ilspr.issue_type = 'Epic', null, coalesce(epic_fs.epic_key, epic_fs.epic_value_key, epic_fs.epic_key2)) as epic_key,
        case
            when ilspr.issue_type = 'Epic' and epic_fs.epic_name is null then ilspr.issue_summary
            when epic_fs.epic_name is null and epic_fs.epic_value_name is null then epic_fs.epic_parent1_epic_name
            when epic_fs.epic_name is null then epic_fs.epic_value_name
            else epic_fs.epic_name
        end as top_epic_name,
        coalesce(epic_fs.top_epic_issue_id, epic_fs.epic_issue_id) as top_epic_issue_id,
        ---reviewed_line reference
        iff(ilspr.issue_type = 'Epic', null, coalesce(epic_fs.top_epic_key, epic_fs.epic_key, epic_fs.epic_value_key)) as top_epic_key,
        case
            when ilspr.project_name in ('Contracts') and ilspr.issue_type = 'Bug'
                then 'Contracts'
            when ilspr.project_name in ('Product-EOR', 'PRODUCT-EOR', 'EOR-Employee App', 'EOR Service Desk') and ilspr.issue_type = 'Bug'
                then 'EOR'
            when ilspr.project_name in ('Admin Dashboard') and ilspr.issue_type = 'Bug'
                then 'Admin'
            when ilspr.project_name in ('Product-Integrations') and ilspr.issue_type = 'Bug'
                then 'Integrations'
            when ilspr.project_name in ('Payments') and ilspr.issue_type = 'Bug'
                then 'Payments'
            when ilspr.project_name in ('CS-DEV') and ijc_fields.team_handling = 'Contract Team' and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV Contracts'
            when ilspr.project_name in ('CS-DEV') and ijc_fields.team_handling = 'EOR Team' and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV EOR'
            when ilspr.project_name in ('CS-DEV') and ijc_fields.team_handling = 'Admin Team' and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV Admin'
            when
                ilspr.project_name in ('CS-DEV')
                and ijc_fields.team_handling = 'Integrations Team'
                and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV Integrations'
            when ilspr.project_name in ('CS-DEV') and ijc_fields.team_handling = 'Payments Team' and ijc_fields.escalated_status_update = 'Escalated'
                then 'CS-DEV Payments'
        end as product_bug_type, --is this one still used?
        case
            when
                ilspr.project_name in ('CS-DEV', 'OSHD')
                and ilspr.issue_type in ('Bug', 'TechOps - Product Bug Reporting & Technical Operations Request', 'Fintech Service Desk')
                and aifhf.has_code_changes = 1
                then 'CS Production Bug'
        --else null
        end as production_bug, --is this one still used?
        case
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and (coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%TechOps%')
                and (coalesce(ilspr.issue_type, aifhf.oshd_request_type2) not in ('TechOps - Deposit Refunds'))
                then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when ilspr.project_key in ('OSHD', 'COHD') and (coalesce(ilspr.issue_type, aifhf.oshd_request_type2) like any ('%EX%', '%HRX%'))
                then 'Employee Experience Service Desk'
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and (
                    coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Fintech%'
                    and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) not ilike '%FinTech - FinCrime%'
                )
                then 'Fintech Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%FinTech - FinCrime%'
                then 'FinCrime Service Desk'
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and (
                    coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Core Operations%'
                    or ilspr.issue_type in ('TechOps - Deposit Refunds')
                )
                then 'Core Operations Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Expansion Operations%'
                then 'Expansion Operations Service Desk'
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Legal - %'
                and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) != 'Legal - GDPR, Privacy and Compliance'
                then 'Legal Service Desk'
            when
                ilspr.project_key in ('OSHD', 'COHD')
                and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) = 'Legal - GDPR, Privacy and Compliance'
                then 'Data Privacy Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Immigration and Mobility%'
                then 'Immigration and Mobility Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) = 'Mobility Sales'
                then 'Mobility Sales Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Customer Success %'
                then 'Customer Success Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Finance %'
                then 'Finance Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%RevOps - %'
                then 'RevOps Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) ilike '%Legal Corp - %'
                then 'Legal Corp Service Desk'
            when ilspr.project_key in ('OSHD', 'COHD') and coalesce(ilspr.issue_type, aifhf.oshd_request_type2) = 'Credit Control - Credit Control'
                then 'Credit Control Service Desk'
        end as ops_service_help_desk_subgroup,
        case
            when ilspr.issue_type = 'Legal - EA/Redline' and ilspr.reporter_name = 'Jira Admin' then 'on_platform'
            when ilspr.issue_type = 'Legal - EA/Redline' and ijc_fields.first_status_updated_by_user in ('Jira Admin', 'Automation for Jira')
                then 'on_platform'
            when
                ilspr.issue_type = 'Legal - EA/Redline'
                and (aifhf.manual_redlines_ea_change_required = 'Yes' or aifhf.manual_redlines_ea_change_required is null)
                then 'off_platform'
            when aifhf.ea_redlines = 'Yes' then 'off_platform'
        end as redlining_type,
        case
            when
                ilspr.issue_type = 'Legal - EA/Redline'
                and ilspr.reporter_name != 'Jira Admin'
                and aifhf.manual_redlines_ea_change_required = 'Yes'
                and aifhf.team_owning_the_request = 'HR Experience'
                then 'Level 3 - Escalated to HRX'
            when
                ilspr.issue_type = 'Legal - EA/Redline' and ilspr.reporter_name != 'Jira Admin' and aifhf.manual_redlines_ea_change_required = 'Yes'
                then 'Level 2 - EA change required'
            when ilspr.issue_type = 'Legal - EA/Redline' and ilspr.reporter_name != 'Jira Admin' then 'Level 1 - Manual redline request'
        end as off_platform_redlining_level,
        case
            --when oid.organization_id is not null then oid.organization_id
            when ilspr.issue_description not ilike '%admin.deel.training%' and active_labels.labels_array::text ilike '%Redlining%'
                then
                    substring(
                        regexp_substr(ilspr.issue_description, 'https://admin.deel.network/organizations\\W+\\w+'),
                        len('https://admin.deel.network/organizations/') + 1
                    )
        end as ea_redlining_organization_id,
        case
            --when coid.contract_oid is not null then coid.contract_oid
            when ilspr.issue_description not ilike '%admin.deel.training%' and active_labels.labels_array::text ilike '%Redlining%'
                then
                    substring(
                        regexp_substr(ilspr.issue_description, 'https://admin.deel.network/contracts\\W+\\w+'),
                        len('https://admin.deel.network/contracts/') + 1
                    )
        end as ea_redlining_contract_oid,
        case
            when aifhf.oshd_request_type2 = 'Mobility Sales Requests' then 'Mobility Sales Processes'
            when aifhf.oshd_request_type2 = 'MSA Negotiations and Redlines' then 'MSA Reviews and Negotiations'
            when aifhf.oshd_request_type2 in ('Create a new external entity ("NEP")', 'Create a New External Entity (Client Support)')
                then 'New Entity Request (Client)'
            when ilspr.project_key = 'GM' then 'Visa Tickets'
            when aifhf.oshd_request_type2 = 'Contractor Withdrawal Investigations'
                then 'Withdrawal Enquiry/Recalls - Contacting PSP'
            when aifhf.oshd_subcategory = 'FIRC and UETR Requests'
                then 'Obtaining NOC/FIRC'
            when aifhf.oshd_request_type2 = 'Requests, Questions & Issues'
                then 'Invoice questions and requests'
            when aifhf.gm_request_type = 'WAV'
                then 'WAV'
            when aifhf.oshd_request_type2 = 'A1 Certificate Request'
                then 'A1'
            when aifhf.oshd_request_type2 = 'Client Payment and Client Invoices' and aifhf.oshd_subcategory = 'EOR deposit towards final invoice'
                then 'EOR Termination - Deposit to Pay Final Invoices'
            when aifhf.oshd_request_type2 = 'Client Payment and Client Invoices' and aifhf.oshd_subcategory = 'Client Payments Reconciliation'
                then 'Client payment reconciliation - Fintech'
            when aifhf.oshd_request_type2 = 'Deel Card' and aifhf.oshd_subcategory in ('Verification Issues', 'Other Issues')
                then 'Deel Card RFI cases'
            when aifhf.oshd_request_type2 = 'Terminations' then 'Terminations'
            when aifhf.oshd_request_type2 = 'Resignations' then 'Resignations'
        end as long_process_category,
        aifhf.manual_long_process_category,
        case
            when long_process_category = 'Mobility Sales Processes' then 'Mobility'
            when long_process_category = 'MSA Reviews and Negotiations' then 'Legal'
            when long_process_category = 'New Entity Request (Client)' then 'Legal Copr'
            when long_process_category = 'Visa Tickets' then 'Mobility'
            when long_process_category = 'Withdrawal Enquiry/Recalls - Contacting PSP' then 'Fintech Support'
            when long_process_category = 'Obtaining NOC/FIRC' then 'Fintech Support'
            when long_process_category = 'Invoice questions and requests' then 'Mobility'
            when long_process_category = 'WAV' then 'Mobility'
            when long_process_category = 'A1' then 'Mobility'
            when long_process_category = 'EOR Termination - Deposit to Pay Final Invoices' then 'Fintech Support'
            when long_process_category = 'Client payment reconciliation - Fintech' then 'Fintech Support'
            when long_process_category = 'Deel Card RFI cases' then 'Fintech Support'
            when long_process_category = 'Terminations' then 'HRX'
            when long_process_category = 'Resignations' then 'HRX'
        end as long_process_team


    from
        issues_preliminary as ilspr
        left join active_issue_field_history_fields as aifhf
            on ilspr.issue_id = aifhf.issue_id
        left join active_issue_multiselect_history_fields as aimfhf
            on ilspr.issue_id = aimfhf.issue_id
        left join issue_field_history_fields as ifhfds
            on ilspr.issue_id = ifhfds.issue_id
        left join int_jira_changelogs_fields as ijc_fields
            on ilspr.issue_id = ijc_fields.issue_id
        left join active_labels_array as active_labels
            on ilspr.issue_id = active_labels.issue_id
        left join linked_issues_fields as linked_if
            on ilspr.issue_id = linked_if.issue_id
        left join parent_child_issues_fields as pcifs
            on ilspr.issue_id = pcifs.parent_id
        left join multiselect_events_inserted_at as mebti
            on ilspr.issue_id = mebti.issue_id
        left join epics_fields as epic_fs
            on ilspr.issue_id = epic_fs.epic_issue_id
        left join first_response_time as frtime
            on ilspr.issue_id = frtime.issue_id
        left join last_comment as last_comment
            on ilspr.issue_id = last_comment.issue_id
        left join sla_starting_timer as slast
            on ilspr.issue_id = slast.issue_id
)

select *
from final
