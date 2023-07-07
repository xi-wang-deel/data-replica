{{ config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
) }}

{% set custom_field_id_list = ('assignee', 'customfield_11196', 'customfield_11195', 'customfield_11145', 'customfield_11108', 'customfield_11192', 'customfield_11109', 'customfield_11193' , 'customfield_11194', 'customfield_10079', 'customfield_10316', 'customfield_10000', 'customfield_10893', 'customfield_10012', 'customfield_10931', 'customfield_10932', 'customfield_10892', 'customfield_10894', 'customfield_10895', 'customfield_10891', 'customfield_11181', 'customfield_11181', 'customfield_10927', 'customfield_10808', 'customfield_10732', 'customfield_11154', 'customfield_10011', 'customfield_10014', 'customfield_11048', 'customfield_11049', 'customfield_10672', 'customfield_11136', 'customfield_11053', 'customfield_10010', 'customfield_10010', 'customfield_10010', 'customfield_10026', 'customfield_10080', 'customfield_10485', 'customfield_10172', 'customfield_10015', 'customfield_10393', 'customfield_10391', 'customfield_10390', 'customfield_10203', 'customfield_10412', 'customfield_10413', 'customfield_10411', 'customfield_10403', 'customfield_10405', 'customfield_10445', 'customfield_10446', 'customfield_10458', 'customfield_10439', 'customfield_10460', 'customfield_10461', 'customfield_10440', 'customfield_10443', 'customfield_10462', 'customfield_10466', 'customfield_10463', 'customfield_10441', 'customfield_10449', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10665', 'customfield_10705', 'customfield_10749', 'customfield_10706', 'customfield_10748', 'customfield_10747', 'customfield_10708', 'customfield_10714', 'customfield_10709', 'customfield_10712', 'customfield_10717', 'customfield_10707', 'customfield_10711', 'customfield_10716', 'customfield_10713', 'customfield_10715', 'customfield_10828', 'customfield_10411', 'customfield_10437', 'customfield_10136', 'customfield_10197', 'customfield_10416', 'customfield_10494', 'customfield_10808', 'customfield_10645', 'customfield_10010', 'customfield_10459', 'customfield_10685', 'customfield_10627', 'customfield_10702', 'customfield_10736', 'customfield_10910', 'customfield_10213', 'customfield_10745', 'customfield_11249', 'customfield_10384', 'customfield_10678', 'customfield_11253', 'customfield_10410', 'customfield_10310', 'customfield_10903', 'customfield_10835', 'customfield_10879', 'customfield_10938', 'customfield_10777', 'customfield_11226', 'customfield_12417', 'customfield_12384', 'customfield_10023',
                               'customfield_11025', 'customfield_10125', 'customfield_10288', 'customfield_10294', 'customfield_10289', 'customfield_10290', 'customfield_10291', 'customfield_10293', 'customfield_10295', 'customfield_10298', 'customfield_10299', 'customfield_10301', 'customfield_10297', 'customfield_10283', 'customfield_11356', 'customfield_10303', 'customfield_10304', 'customfield_10305', 'customfield_12408', 'customfield_12454','customfield_12452','customfield_12453', 'customfield_11225', 'customfield_12541', 'customfield_12520', 'customfield_12545', 'customfield_12479', 'customfield_12478', 'customfield_10204', 'customfield_10282', 'customfield_12436', 'customfield_12411', 'customfield_12443', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980', 'customfield_10675', 'customfield_10788', 'customfield_10787', 'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611', 'customfield_12655', 'customfield_12657', 'customfield_11088', 'customfield_10767', 'customfield_12692', 'customfield_12704', 'customfield_12705', 'customfield_12656', 'customfield_12721', 'customfield_12862', 'customfield_12722', 'customfield_12864', 'customfield_12730', 'customfield_12731', 'description', 'customfield_12726', 'customfield_12725', 'customfield_12727', 'customfield_12729', 'customfield_12732', 'customfield_12733', 'customfield_12734', 'customfield_12735', 'customfield_12737', 'customfield_12738', 'duedate', 'customfield_12894', 'customfield_12814', 'customfield_12817', 'customfield_12890', 'customfield_12918', 'customfield_12917', 'customfield_12921', 'customfield_12944', 'customfield_12942', 'customfield_12943', 'customfield_12948', 'customfield_12945', 'customfield_12915', 'customfield_12981', 'customfield_11210', 'customfield_10940', 'customfield_12469') %}

with issue_field_history as ( -- noqa: PRS
    select *
    from {{ ref('stg_jira_deel__issue_field_history') }} -- noqa: PRS
    where field_id in {{ custom_field_id_list }}
),

active_issue_field_history as (
    select *
    from issue_field_history
    where is_active = true
),

active_issue_multiselect_history as (
    select *
    from {{ ref('stg_jira_deel__issue_multiselect_history') }}
    where is_active = true
),

issue_multiselect_history_all_labels as (
    select *
    from {{ ref('stg_jira_deel__issue_multiselect_history') }}
    where field_id = 'labels'
),

int_jira_changelogs as (
    select *
    from {{ ref('int_jira_changelogs') }}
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
    select *
    from {{ ref('stg_jira_deel__epic') }}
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

issue_domain as (
    select
        ifh.issue_id,
        fo.field_option_name as issue_domain
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_12417')
        and ifh.value is not null
),

sop_l2_escalation_subcategory as (
    select
        ifh.issue_id,
        fo.field_option_name as l2_and_l3_main_or_sub_category
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10777', 'customfield_12443', 'customfield_10627', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980', 'customfield_10460', 'customfield_10461', 'customfield_10463', 'customfield_10675', 'customfield_10441', 'customfield_10788', 'customfield_10787', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611')
    qualify row_number() over(partition by ifh.issue_id order by ifh.field_updated_at) = 1 --supposed to be only 1 field per new SOP, but need to qualify to prevent failure for past tickets
),

issues as (
    select
        ji.issue_id,
        ji.created_at,
        ji.due_date as due_date,
        ji.key as issue_key,
        ji.summary as issue_summary,
        ji.description as issue_description,
        re.name as resolution,
        ji.resolved as resolved_at,
        pr.key as project_key,
        pr.project_name,
        case
            when pr.name in ('Home', 'Treasury')
            then 'Product'
            else proy.name
        end as project_category,
        u.user_name as assignee_name,
        u.email as assignee_email,
        u3.id as reporter_id,
        u3.user_name as reporter_name,
        u3.email as reporter_email,
        u2.user_name as lead_name,
        gr.group_name as user_group_dev,
        iff(gr3.group_name in ('Employee Experience', 'HR Experience'), true, false) as is_reporter_employee_experience,
        coalesce(prio.priority, 'No priority') as priority,
        coalesce(prio.priority_order, '5) No priority') as priority_order,
        sc.name as status_category,
        st.status_name,
        it.issue_type,
        case
            when datediff('day',created_at,current_date()) > 30 then ' 30 days +'
            else to_char(created_at,'yyyy-mm-dd')
        end as created_date_category,
        uga_rep.user_groups as reporter_groups,
        rt.name as form_name,
        ido.issue_domain,
        l2sub.l2_and_l3_main_or_sub_category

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
        left join user_group_array as uga_rep
            on uga_rep.user_id = ji.reporter
        left join request as req
            on req.issue_id = ji.issue_id
        left join request_type as rt
            on rt.request_id = req.request_type_id
        left join issue_domain as ido
            on ji.issue_id = ido.issue_id
        left join sop_l2_escalation_subcategory as l2sub
            on l2sub.issue_id = ji.issue_id
),

bug_discovery as (
    select
        ifh.issue_id,
        fo.field_option_name as name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_10079')
),

ticket_legal_region as (
    select
        ifh.issue_id,
        fo.field_option_name as assigned_region_legal
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_10316')
),

gtm_release_date as (
    select
        issue_id,
        value as release_date
    from active_issue_field_history
    where field_id = 'customfield_10893'
),

gtm_release_status as (
    select
        ifh.issue_id,
        fo.field_option_name as release_status
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_10012')
),

gtm_release_pm as (
    select
        issue_id,
        value as release_pm
    from active_issue_field_history
    where field_id = 'customfield_10931'
),

gtm_product_ops as (
    select
        issue_id,
        value as product_ops
    from active_issue_field_history
    where field_id = 'customfield_10932'
),

gtm_release_tier as (
    select
        ifh.issue_id,
        fo.field_option_name as release_tier
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_10892')
),

gtm_release_product_area as (
    select
        imh.issue_id,
        array_agg(fo.field_option_name) as release_product_area
    from
        active_issue_multiselect_history as imh
        left join field_option as fo
            on fo.id = imh.value
    where imh.field_id in ('customfield_10894')
    group by 1
),

gtm_release_type as (
    select
        imh.issue_id,
        array_agg(fo.field_option_name) as release_type
    from
        active_issue_multiselect_history as imh
        left join field_option as fo
            on fo.id = imh.value
    where imh.field_id in ('customfield_10895')
    group by 1
),

gtm_release_item as (
    select
        ifh.issue_id,
        fo.field_option_name as gtm_item
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_10891')
),

gtm_financial_implications as (
   select
        ifh.issue_id,
        fo.field_option_name as financial_implications
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_11181')
),

gtm_caused_by_issue_financial_implications as (
   select
        ji.issue_id,
        il.related_issue_id as caused_by_issue_id,
        fo.field_option_name as caused_by_issue_financial_implications
    from
        issue_link as il
        join issue as ji
            on ji.issue_id = il.issue_id
            and ji._fivetran_deleted = false
        join issue as ji2
            on ji2.issue_id = il.related_issue_id
            and ji._fivetran_deleted = false
        join active_issue_field_history as ifh
            on ji2.issue_id = ifh.issue_id
        join field_option as fo
            on fo.id::text = ifh.value::text
    where
        ifh.field_id in ('customfield_11181')
        and fo.field_option_name is not null
),

gtm_stakeholders as (
    select
        imh.issue_id,
        array_agg(fo.field_option_name) as stakeholders
    from
        active_issue_multiselect_history as imh
        left join field_option as fo
            on fo.id = imh.value
    where
        imh.field_id in ('customfield_10927')
    group by 1
),

gtm_caused_by_issue as (
    select
        ji.issue_id,
        array_agg(il.related_issue_id) as caused_by_issue_ids,
        array_agg(ji2.key) as caused_by_issue_keys,
        array_agg(st.name) as caused_by_issue_statuses
    from
        issue_link as il
        left join issue as ji
            on ji.issue_id = il.issue_id
        left join issue as ji2
            on ji2.issue_id = il.related_issue_id
        left join status as st
            on st.id = ji2.status
    where
        il.relationship = 'is caused by'
        and ji.project ='10253'
    group by 1
),

gtm_caused_by_child_issue as (
    select
        ji2.issue_id as child_issue_id,
        count(ji2.issue_id) as ct_child_issues,
        count(case when st.name in ('Closed', 'Ready to Deploy', 'Done') then ji2.issue_id end) as ct_closed_child_issues
    from
        issue as ji
        left join issue as ji2
            on ji.parent_id = ji2.issue_id
        left join status as st
            on st.id = ji.status
    group by 1
),

all_countries as (
    select
        ifh.issue_id,
        fo.field_option_name as all_countries
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_10808')
),

is_customer_request as (
    select
        ifh.issue_id,
        fo.field_option_name as is_customer_request
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_10732')
),

ea_redlines as (
    select
        ifh.issue_id,
        fo.field_option_name as ea_redlines
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_11154')
),

epic as (
    select
        ji.issue_id,
        ep.epic_name as epic_name,
        ep.epic_key,
        try_cast(ifh.value as integer ) as epic_value
    from -- noqa: PRS
        issue as ji
        left join source_epic as ep
            on ep.epic_key = ji.key
        left join active_issue_field_history as ifh
            on ifh.issue_id = ji.issue_id
            and ifh.field_id in ('customfield_10011', 'customfield_10014')
            and ifh.value is not null

),

epic1 as (
    select
        epic.issue_id,
        epic1.epic_issue_id,
        epic1.epic_key,
        epic1.epic_name as name,
        count(*) as count
    from
        source_epic as epic1
        left join epic
            on epic.epic_value = epic1.epic_issue_id
    group by 1, 2, 3, 4
),

epic_parent as (
    select
        ji.issue_id,
        ji.key,
        ji2.issue_id as epic_issue_id,
        ji2.key as epic_key,
        coalesce(ji5.issue_id, ji4.issue_id, ji3.issue_id, ji2.issue_id) as top_epic_issue_id,
        coalesce(ji5.key, ji4.key, ji3.key, ji2.key) as top_epic_key,
        ji.summary as summary,
        ji2.summary as epic_parent_id_summary
    from -- noqa: PRS
        issue as ji
        left join issue as ji2
            on ji2.issue_id = ji.parent_id
            and ji.parent_id is not null
        left join issue as ji3
            on ji3.issue_id = ji2.parent_id
            and ji2.parent_id is not null
        left join issue as ji4
            on ji4.issue_id = ji3.parent_id
            and ji3.parent_id is not null
        left join issue as ji5
            on ji5.issue_id = ji4.parent_id
            and ji4.parent_id is not null
    where epic_issue_id is not null
),

epic_parent1 as (
    select
        epic_parent.issue_id,
        epic_parent.key,
        epic_parent.epic_issue_id,
        epic_parent.epic_key,
        epic_parent.top_epic_issue_id,
        epic_parent.top_epic_key,
        epic_parent.summary,
        epic_parent.epic_parent_id_summary,
        ep.name
    from
        epic_parent
        left join source_epic as ep
            on ep.epic_key = epic_parent.top_epic_key
),

commits_pr as (
    select
        ifh.issue_id,
        1 as has_code_changes
    from active_issue_field_history as ifh
    where
        ifh.field_id = 'customfield_10000'
        and ifh.value is not null
        and ifh.value != '{}'
),

main_category__payments as (
    select
        issue_id,
        field_option_name as main_category__payments
    from int_jira_changelogs
    where
        field_name = 'Main-category - Payments'
        and field_option_name is not null
        and update_is_active = 'TRUE'
),

team_handling as (
    select
        jcl.issue_id,
        max(case when jcl.field_name = 'Team Handling' then jcl.field_option_name end) as team_handling,
        max(case when jcl.field_name = 'Team  Handling' then jcl.field_option_name end) as team__handling,
        max(case when jcl.field_name = 'Team Handling' then jcl.field_updated_at end) as team_handling_last_update_at,
        max(case when jcl.field_name = 'Team  Handling' then jcl.field_updated_at end) as team__handling_last_update_at
    from int_jira_changelogs as jcl
    where
        -- OPS SD Category = Fintech Service Desk, then use: 'Team  Handling' (with 2 spaces in between)
        -- OPS SD Category = product bug reporting, then use: 'Team Handling' (with 1 space in between)
        jcl.field_name in ('Team Handling', 'Team  Handling')
        and jcl.field_option_name is not null
        and jcl.update_is_active = 'TRUE'
    group by 1
),

new_oshd_tier as (
    select
        ifh.issue_id,
        fo.field_option_name as oshd_tier
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_11048')
),

new_oshd_product_team_owning_issue as (
    select
        ifh.issue_id,
        fo.field_option_name as product_team_owning_oshd_issue
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_11049')
),

new_oshd_gap_cause as (
    select
        issue_id,
        value as oshd_cause
    from active_issue_field_history
    where field_id = 'customfield_10672'
),

new_oshd_issue_sub_category as (
    select
        issue_id,
        value as oshd_issue_sub_category
    from active_issue_field_history
    where field_id = 'customfield_11136'
),

new_oshd_notes as (
    select
        issue_id,
        value as oshd_notes
    from active_issue_field_history
    where field_id = 'customfield_11053'
),

sop_team as (
    select
        ifh.issue_id,
        fo.field_option_name as sop_team
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12657'
),

sop_escalate_to as (
    select
        ifh.issue_id,
        fo.field_option_name as sop_escalate_to
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12656'
),

is_this_for_eor_or_gp as (
    select
        ifh.issue_id,
        fo.field_option_name as is_this_for_eor_or_gp
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12469'
),

payments_oshd_tier as (
    select
        th.issue_id,
        -- Based on the below logic, a ticket can be both in Tier 2 & 3 at the same time.
        -- The precedence here should be on basis of which team updated the issue last.
        -- As a result, a ticket can swing back-and-forth between being in Tier 2 and 3.
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling in ('Payments Engineering Team', 'Contracts Engineering Team', 'EOR Engineering Team', 'Integrations Engineering Team', 'Onboarding Engineering Team', 'Platform Engineering Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end
                    )
            else
                -- TIER 2 definitions:
                coalesce(
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'New Escalation', 'Subtask') and th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team') then 'Tier 2' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling is null and th.team_handling in ('Fintech Ops', 'Technical Operations') then 'Tier 2' end,
                    case when i.issue_type in ('New Escalation', 'TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Fintech Ops' then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling in ('Payments Engineering Team', 'Contracts Engineering Team', 'EOR Engineering Team', 'Integrations Engineering Team', 'Onboarding Engineering Team', 'Platform Engineering Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end,
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team_handling = 'Payments Team' then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling in ('Payments Engineering Team', 'Contracts Engineering Team', 'EOR Engineering Team', 'Integrations Engineering Team', 'Onboarding Engineering Team', 'Platform Engineering Team') then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end,
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team__handling = 'Payments Engineering Team' and th.team_handling = 'Payments Team' then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'New Escalation', 'Subtask') and th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team') then 'Tier 2' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Fraudulent Contractor Invoice Reversal', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'Subtask') and th.team__handling is null and th.team_handling in ('Fintech Ops', 'Technical Operations') then 'Tier 2' end,
                case when i.issue_type in ('New Escalation', 'TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Fintech Ops' then 'Tier 2' end
            )
        end as payments_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
    where i.project_key = 'OSHD'
),

payin_oshd_tier as (
    select
        th.issue_id,
        case when (
                (issue_type in ('FinTech - Invoices', 'FinTech - Fraudulent Contractor Invoice Reversal')
                    AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team')
                        OR th.team_handling in ('Fintech Ops', 'Technical Operations')))
                    OR
                (issue_type in ('TechOps - Contracts','TechOps - Invoices','TechOps - Deposit Refunds','TechOps - EOR','TechOps - Other')
                    AND (th.team__handling in ('Cards Operations Team', 'FinTech Operations Team', 'Payments Operations Team')
                        OR th.team_handling in ('Fintech Ops')))
                    OR
                (issue_type = 'TechOps - Payments'
                    AND main_category__payments in ('Client Invoices & Payment')
                    AND (th.team_handling in ('Technical Operations', 'Fintech Ops')))
                    )
            then 'Tier 2' end as payin_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
        left join main_category__payments as mcp
            on th.issue_id = mcp.issue_id
    where i.project_key = 'OSHD'
),

payout_oshd_tier as (
    select
        th.issue_id,
        case when (
                (issue_type in ('FinTech - EOR Payments', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others')
                    AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team')
                        OR th.team_handling in ('Fintech Ops', 'Technical Operations')))
                    OR
                (issue_type = 'TechOps - Payments'
                    AND main_category__payments in ('Contractor Withdrawals', 'EOR Payments')
                    AND (th.team_handling in ('Technical Operations', 'Fintech Ops')))
                    )
            then 'Tier 2' end as payout_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
        left join main_category__payments as mcp
            on th.issue_id = mcp.issue_id
    where i.project_key = 'OSHD'
),

updated_oshd_tiers as (
    select
        i.issue_id,

        -- TIER 3 definitions (updated):
        case when sop_t.sop_team = 'Pay-Ins' and sop_et.sop_escalate_to = 'Pay-Ins' then 'Tier 3' end as payin_oshd_tier_3,
        case when sop_t.sop_team = 'Pay-Outs' and sop_et.sop_escalate_to = 'Pay-Outs' then 'Tier 3' end as payout_oshd_tier_3,
        -- This is not enough here, we'll need to further split Deel Card & Advance to separate categories with further mapping:
        --case when sop_t.sop_team = 'Deel Card & Advance' and sop_et.sop_escalate_to = 'Deel Card & Advance' then 'Tier 3' end as deel_card_and_advance_oshd_tier_3,
        case
            when (
                    (sop_t.sop_team = 'Deel Card & Advance' and sop_et.sop_escalate_to = 'Deel Card & Advance')
                    and (i.issue_type = 'FinTech - Deel Advance'
                    or i.l2_and_l3_main_or_sub_category in ('Deel Advance Eligibility', 'Deel Advance Repayment', 'Deel Advance Other', 'Deel Advance')
                    or i.issue_domain = 'Deel Advance')
                ) then 'Tier 3'
            end as deel_advance_oshd_tier_3,
        case
            when (
                    (sop_t.sop_team = 'Deel Card & Advance' and sop_et.sop_escalate_to = 'Deel Card & Advance')
                    and (i.issue_type = 'FinTech - Deel Card'
                    or i.l2_and_l3_main_or_sub_category in('Deel Card','Verification Issues','Transactions','Transaction Disputes','Information Update','Mastercard replacements')
                    or i.issue_domain = 'Deel Card')
                ) then 'Tier 3'
            end as deel_card_oshd_tier_3,
        -- Here comes the undefined ones that are neither Deel Card, nor Deel Advance...
        -- This is needed, because the above split might not be accurate.
        case
            when (
                    (sop_t.sop_team = 'Deel Card & Advance' and sop_et.sop_escalate_to = 'Deel Card & Advance')
                    and deel_advance_oshd_tier_3 is null
                    and deel_card_oshd_tier_3 is null
                ) then 'Tier 3'
            end as deel_undefined_card_and_advance_oshd_tier_3
    from issues as i
        left join sop_team as sop_t
            on i.issue_id = sop_t.issue_id
        left join sop_escalate_to as sop_et
            on i.issue_id = sop_et.issue_id
    where i.project_key = 'OSHD'
),

deel_card_oshd_tier as (
    select
        th.issue_id,
        -- TIER 2 definition:
        case when (
                (issue_type in ('FinTech - Deel Card')
                    AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team')
                        OR th.team_handling in ('Fintech Ops', 'Technical Operations')))
                    OR
                (issue_type = 'TechOps - Payments'
                    AND main_category__payments in ('Deel Card')
                    AND (th.team__handling in ('Cards Operations Team', 'Fintech Customer Operations Team', 'FinTech Operations Team', 'Technical Operations Team') or th.team_handling in ('Technical Operations', 'Fintech Ops')))
                    )
            then 'Tier 2' end as deel_card_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
        left join main_category__payments as mcp
            on th.issue_id = mcp.issue_id
    where i.project_key = 'OSHD'
),

deel_advance_oshd_tier as (
    select
        th.issue_id,
        case when (
                (issue_type in ('FinTech - Deel Advance')
                    AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team')
                        OR th.team_handling in ('Fintech Ops', 'Technical Operations')))
                    OR
                (issue_type = 'TechOps - Payments'
                    AND main_category__payments in ('Deel Advance')
                    AND (th.team__handling in ('Technical Operations') or th.team_handling in ('Fintech Ops')))
                    )
            then 'Tier 2' end as deel_advance_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
        left join main_category__payments as mcp
            on th.issue_id = mcp.issue_id
    where i.project_key = 'OSHD'
),

onboarding_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Onboarding Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Onboarding Engineering Team' or th.team_handling = 'Onboarding Team') then 'Tier 3' end
                    )
            else
                coalesce(
                -- TIER 2 definitions:
                    case when i.issue_type = 'TechOps - Onboarding' and th.team_handling = 'Technical Operations' then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Onboarding Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Onboarding Engineering Team' or th.team_handling = 'Onboarding Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Onboarding Team' then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Onboarding Engineering Team' or th.team_handling = 'Onboarding Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type = ('TechOps - Onboarding') and th.team_handling = ('Technical Operations') then 'Tier 2' end
                )
        end as onboarding_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
    where i.project_key = 'OSHD'
),

platform_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Platform Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Platform Engineering Team' or th.team_handling = 'Platform Team') then 'Tier 3' end
                    )
            else
                coalesce(
                -- TIER 2 definitions:
                    case when i.issue_type = ('TechOps - Platform') and th.team_handling = ('Technical Operations') then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Platform Team' then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Platform Engineering Team' or th.team_handling = 'Platform Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Platform Team' then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others', 'FinTech - FinCrime - 2FA Reset', 'FinTech - FinCrime - Background Checks', 'FinTech - FinCrime - Fraud Incidents', 'FinTech - FinCrime - Reviews', 'FinTech - Fraudulent Contractor Invoice Reversal', 'Subtask') and (th.team__handling = 'Platform Engineering Team' or th.team_handling = 'Platform Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type = ('TechOps - Platform') and th.team_handling = ('Technical Operations') then 'Tier 2' end
                )
        end as platform_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
    where i.project_key = 'OSHD'
),

contracts_core_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when (i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') or ort2.value = 'Non-Shield Contracts (OSHD)') and th.team_handling in ('Contract Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling = 'Contracts Engineering Team' or th.team_handling = 'Contract Team') then 'Tier 3' end
                    )
            else
                 coalesce(
                -- TIER 2 definitions:
                    case when (i.issue_type = ('TechOps - Contracts') OR ort2.value = 'Non-Shield Contracts (OSHD)') and th.team_handling = ('Technical Operations') then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when (i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') or ort2.value = 'Non-Shield Contracts (OSHD)') and th.team_handling in ('Contract Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling = 'Contracts Engineering Team' or th.team_handling = 'Contract Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when (i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') or ort2.value = 'Non-Shield Contracts (OSHD)') and th.team_handling in ('Contract Team') then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling = 'Contracts Engineering Team' or th.team_handling = 'Contract Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when (i.issue_type = ('TechOps - Contracts') OR ort2.value = 'Non-Shield Contracts (OSHD)') and th.team_handling = ('Technical Operations') then 'Tier 2' end
                )
        end as contracts_core_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
        left join (
            select
                ifh.issue_id,
                ifh.value
            from active_issue_field_history as ifh
            where
                ifh.field_id in ( 'customfield_10010')
                and ifh.value is not null
        ) ort2 on th.issue_id = ort2.issue_id
    where i.project_key = 'OSHD'
),

extra_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts') and ort2.value = 'Extra' and th.team_handling in ('Contracts Extra Team') then 'Tier 3' end
            else
             coalesce(
                -- TIER 2 definitions:
                    case when i.issue_type in ('TechOps - Contracts') and ort2.value = 'Extra' and th.team_handling in ('Technical Operations') then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts') and ort2.value = 'Extra' and th.team_handling in ('Contracts Extra Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts') and ort2.value = 'Extra' and th.team_handling in ('Contracts Extra Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type in ('TechOps - Contracts') and ort2.value = 'Extra' and th.team_handling in ('Technical Operations') then 'Tier 2' end
                )
        end as extra_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
        left join (
            select
                ifh.issue_id,
                ifh.value
            from
                issue_field_history as ifh
            where
                ifh.field_id in ( 'customfield_10010')
                and ifh.is_active = true
                and ifh.value is not null
        ) ort2 on th.issue_id = ort2.issue_id
    where i.project_key = 'OSHD'
),

shield_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                    case when ort2.value = 'IC Contracts (Shield)' and th.team_handling in ('Contract Team') then 'Tier 3' end
            else
             coalesce(
                -- TIER 2 definitions:
                    case when ort2.value = 'IC Contracts (Shield)' and th.team_handling in ('Technical Operations') then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when ort2.value = 'IC Contracts (Shield)' and th.team_handling in ('Contract Team') then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when ort2.value = 'IC Contracts (Shield)' and th.team_handling in ('Contract Team') then 'Tier 3' end,
                -- TIER 2 definitions:
                case when ort2.value = 'IC Contracts (Shield)' and th.team_handling in ('Technical Operations') then 'Tier 2' end
                )
        end as shield_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
        left join (
            select
                ifh.issue_id,
                ifh.value
            from
                issue_field_history as ifh
            where
                ifh.field_id in ( 'customfield_10010')
                and ifh.is_active = true
                and ifh.value is not null
        ) ort2 on th.issue_id = ort2.issue_id
    where i.project_key = 'OSHD'
),

integrations_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Integrations Team' then 'Tier 3' end
            else
             coalesce(
                -- TIER 2 definitions:
                    case when i.issue_type = 'TechOps - Integrations' and th.team_handling = 'Technical Operations' then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Integrations Team' then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling = 'Integrations Team' then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type = 'TechOps - Integrations' and th.team_handling = 'Technical Operations' then 'Tier 2' end
                )
        end as integrations_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
    where i.project_key = 'OSHD'
),

api_oshd_tier as (
    select
        th.issue_id,
        coalesce(
            -- TIER 3 definitions:
            case when i.issue_type = 'TechOps - Product API' and th.team_handling = 'Product API Team' then 'Tier 3' end,
            -- TIER 2 definitions:
            case when i.issue_type = 'TechOps - Product API' and th.team_handling = 'Technical Operations' then 'Tier 2' end
        ) as api_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
    where i.project_key = 'OSHD'
),

eor_oshd_tier as (
    select
        th.issue_id,
        case
        -- If both "Team Handling" and "Team  Handling" are relevant, the team that updated last is the relevant
        when (team_handling_last_update_at is not null) and (team__handling_last_update_at is not null) then
            case
            when team__handling_last_update_at > team_handling_last_update_at then
                -- TIER 3 definitions:
                coalesce(
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling in ('EOR Team','Payroll Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling in ('EOR Engineering Team', 'Payroll Engineering Team') or th.team_handling in ('EOR Team', 'Payroll Team')) then 'Tier 3' end
                    )
            else
                -- TIER 2 definitions:
                coalesce (
                    case when i.issue_type = 'TechOps - EOR' and th.team_handling = 'Technical Operations' then 'Tier 2' end,
                -- TIER 3 definitions:
                    case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling in ('EOR Team','Payroll Team') then 'Tier 3' end,
                    case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling in ('EOR Engineering Team', 'Payroll Engineering Team') or th.team_handling in ('EOR Team', 'Payroll Team')) then 'Tier 3' end
                    )
            end
        -- In any other case, we use the following definition:
        else
            coalesce(
                -- TIER 3 definitions:
                case when i.issue_type in ('TechOps - Contracts', 'TechOps - Deposit Refunds', 'TechOps - EOR', 'TechOps - Home', 'TechOps - Integrations', 'TechOps - Invoices', 'TechOps - Onboarding', 'TechOps - Other', 'TechOps - Platform', 'TechOps - Sorted', 'Subtask') and th.team_handling in ('EOR Team','Payroll Team') then 'Tier 3' end,
                case when i.issue_type in ('FinTech - Deel Advance', 'FinTech - Deel Card', 'FinTech - EOR Payments', 'FinTech - Invoices', 'FinTech - Others', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others') and (th.team__handling in ('EOR Engineering Team', 'Payroll Engineering Team') or th.team_handling in ('EOR Team', 'Payroll Team')) then 'Tier 3' end,
                -- TIER 2 definitions:
                case when i.issue_type = 'TechOps - EOR' and th.team_handling = 'Technical Operations' then 'Tier 2' end
                )
        end as eor_oshd_tier
    from
        team_handling as th
        left join issues as i
            on th.issue_id = i.issue_id
    where i.project_key = 'OSHD'
),

assignees as (
    select
        jcl.issue_id,
        count(distinct jcl.field_value_updated) as number_of_assignees
    from int_jira_changelogs jcl
    where
        jcl.field_name = 'Assignee'
        and jcl.field_value_updated is not null
    group by 1
),

escalated as (
    select
        jcl.issue_id,
        jcl.status_update,
        count(*) as count
    from int_jira_changelogs as jcl
    where
        jcl.field_name = 'Status'
        and jcl.status_update = 'Escalated' --and jcl.update_is_active = 'TRUE'
    group by 1,2
),

last_field_update as (
    select
        jcl.issue_id,
        max(jcl.field_updated_at) as last_field_update_date
    from int_jira_changelogs as jcl
    group by 1
),

last_status_update as (
    select
        jcl.issue_id,
        jcl.field_updated_at as last_status_update_date,
        jcl.user_name as last_status_updated_by_user
    from int_jira_changelogs as jcl
    where jcl.field_name = 'Status'
    qualify row_number() over (partition by jcl.issue_id order by jcl.field_updated_at desc) = 1
),

last_comment as (
    select
        co.issue_id,
        max(co.updated) as last_comment_date
    from comment as co
    group by 1
),

story_points as (
    select
        ji.issue_id,
        round(coalesce(ifh.value,1),2) as story_points
    from -- noqa: PRS
        issue as ji
        left join active_issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
    where ifh.field_id in ('customfield_10026')
),

reopened_status as (
    select
        ji.issue_id,
        max(jcl.field_updated_at) as last_reopening,
        count(*) as times_reopened
    from issues as ji
        left join int_jira_changelogs as jcl
            on jcl.issue_id = ji.issue_id
    where
        jcl.field_name = 'Status'
        and jcl.status_update ilike 'reopened'
    group by 1
),

category_of_the_issue as (
    select
        ji.issue_id,
        fo.field_option_name as issue_category
    from -- noqa: PRS
        issue as ji
        left join issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
        left join field_option as fo
            on fo.id = ifh.value
    where
        ifh.field_id in ('customfield_10080')
        and ifh.is_active = true
),

oshd_team_handling as (
    select
        ifh.issue_id,
        fo.field_option_name as oshd_team_handling
    from
        active_issue_field_history as ifh
        join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10485')
        and ifh.value is not null
),

time_to_assign as (
    select
        issue_id,
        min(field_updated_at) as first_assigned_at
    from issue_field_history
    where
        field_id = 'assignee'
        and value is not null
    group by 1
),

client_name_request as (
    select
        ifh.issue_id,
        ifh.value
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10172')
        and ifh.value is not null
),

ticket_start_date as (
    select distinct
        ifh.issue_id,
        ifh.value as ticket_start_date
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10015')
        and ifh.value is not null
),

impact_field as (
    select distinct
        ifh.issue_id,
        ifh.value as impact_field
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10393')
        and ifh.value is not null
),

target_kpi as (
    select distinct
        ifh.issue_id,
        ifh.value as target_kpi
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10391')
        and ifh.value is not null
),

ticket_size as (
    select distinct
        ifh.issue_id,
        fo.field_option_name as ticket_size
    from
        active_issue_field_history as ifh
        join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10390')
        and ifh.value is not null
),

legal_request_summary as (
    select
        ji.issue_id,
        left(ji.issue_summary,(charindex(' - ', issue_summary)) - 1) as legal_summary_type
    from issues as ji
    where ji.project_key in ('LSD', 'DL')
),

legal_request_type as (
    select
        ifh.issue_id,
        fo.field_option_name as name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10203', 'customfield_10412')
        and ifh.value is not null
),

incorrectly_requested as (
    select
        ifh.issue_id,
        fo.field_option_name as name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10413')
        and ifh.value is not null
),

corresponding_type_of_this_request as (
    select
        ifh.issue_id,
        fo.field_option_name as name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10411')
        and ifh.value is not null
),

decline_reason as (
    select
        ifh.issue_id,
        fo.field_option_name as name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10403', 'customfield_10405')
        and ifh.value is not null
    qualify row_number() over(partition by ifh.issue_id order by ifh.field_updated_at) = 1
),

oshd_subcategory as (
    select
        ifh.issue_id,
        fo.field_option_name as name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ( 'customfield_10445', 'customfield_10446', 'customfield_10458', 'customfield_10439',
                                'customfield_10460', 'customfield_10461', 'customfield_10440', 'customfield_10443',
                                'customfield_10462', 'customfield_10466', 'customfield_10463', 'customfield_10441',
                                'customfield_10449', 'customfield_10438', 'customfield_10444', 'customfield_10442',
                                'customfield_10453', 'customfield_10454', 'customfield_10665', 'customfield_10705'
        )
        and ifh.value is not null
    qualify row_number() over(partition by ifh.issue_id order by ifh.field_updated_at, ifh.field_id) = 1
),

oshd_subcategory_2 as (
    select
        ifh.issue_id,
        fo.field_option_name as name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10749', 'customfield_10706', 'customfield_10748', 'customfield_10747',
                                'customfield_10708', 'customfield_10714', 'customfield_10709', 'customfield_10712',
                                'customfield_10717', 'customfield_10707', 'customfield_10711', 'customfield_10716',
                                'customfield_10713', 'customfield_10715', 'customfield_10828'
        )
        and ifh.value is not null
    qualify row_number() over(partition by ifh.issue_id order by ifh.field_updated_at, ifh.field_id) = 1
),

oshd_gap_type as (
    select
        ifh.issue_id,
        fo.field_option_name as name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10411')
        and ifh.value is not null
        and fo.field_option_name not in ('Common', 'Gap', 'Complex', 'Incorrectly Requested') --Exclude previous categories that were replaced
),

oshd_is_bug as (
    select
        ifh.issue_id,
        true as is_bug
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10437')
        and ifh.value is not null
        and fo.field_option_name = 'Bug'
),

contractor_email1 as (
    select distinct
        ifh.issue_id,
        trim(lower(ifh.value)) as contractor_email1
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10136')
        and ifh.value is not null
        and ifh.value ilike '%@%'
        and trim(ifh.value) not like '% %'
),

contractor_email2 as (
    select distinct
        ifh.issue_id,
        trim(lower(ifh.value)) as contractor_email2
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10197')
        and ifh.value is not null
        and ifh.value ilike '%@%'
        and trim(ifh.value) not like '% %'
),

sla_starting_timer as (
    select
        ji.issue_id,
        coalesce(rs.last_reopening, ji.created_at) as sla_starting_timer,
        case
            when datediff('day',coalesce(rs.last_reopening, ji.created_at),current_date()) > 30 then ' 30 days +'
            else to_char(coalesce(rs.last_reopening, ji.created_at),'yyyy-mm-dd')
        end as sla_starting_timer_category
    from
        issues as ji
        left join reopened_status as rs
            on ji.issue_id = rs.issue_id
),

first_response_time as (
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

team_owner as (
    select
        ifh.issue_id,
        fo.field_option_name as team_owning_the_request
    from active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where
        ifh.field_id in ('customfield_10416')
        and ifh.value is not null
),

employment_country as (
    select
        ifh.issue_id,
        fo.field_option_name as employment_country
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where
        ifh.field_id in ('customfield_10494', 'customfield_10808')
        and ifh.value is not null
    qualify row_number() over(partition by ifh.issue_id order by ifh.field_updated_at) = 1
),

deel_user_profile_id as (
    select
        ifh.issue_id,
        ifh.value as admin_link_to_the_profile,
        split_part(split_part(ifh.value, 'users/',2),'/',1) as vitally_id
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10645')
        and ifh.value is not null
),

oshd_request_type2 as (
    select
        ifh.issue_id,
        ifh.value
    from active_issue_field_history as ifh
    where
        ifh.field_id in ( 'customfield_10010')
        and ifh.value is not null
),

withdrawal_provider as (
    select
        ifh.issue_id,
        case
            when fo.field_option_name ilike '%jpm%' then 'jpmorgan'
            when fo.field_option_name = 'Bank Transfer (SWIFT / Local Bank)' then 'bts'
            else lower(fo.field_option_name)
        end as withdrawal_provider
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where
        ifh.field_id in ('customfield_10459')
        and ifh.value is not null
),

withdrawal_currency as (
    select
        ifh.issue_id,
        substring(fo.field_option_name,-3,3) as withdrawal_currency
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where
        ifh.field_id in ('customfield_10685')
        and ifh.value is not null
),

eor_main_category as (
    select
        ifh.issue_id,
        fo.field_option_name as eor_main_category
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where
        ifh.field_id in ('customfield_10627')
        and ifh.value is not null
),

what_is_lacking as (
    select
        ifh.issue_id,
        fo.field_option_name as what_is_lacking_escalation_reason,
        u.user_name as what_is_lacking_author_name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
        left join jira_user as u
            on ifh.author_id = u.id
    where
        ifh.field_id in ('customfield_10702')
        and fo.field_option_name is not null
),

what_type_of_access_is_required as (
    select
        ifh.issue_id,
        fo.field_option_name as what_type_of_access_is_required,
        u.user_name as what_type_of_access_is_required_author_name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
        left join jira_user as u
            on ifh.author_id = u.id
    where
        ifh.field_id in ('customfield_10736') and
         fo.field_option_name is not null
),

reasons_for_handover as (
    select
        ifh.issue_id,
        fo.field_option_name as reasons_for_handover,
        u.user_name as reasons_for_handover_author_name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
        left join jira_user as u
            on ifh.author_id = u.id
    where
        ifh.field_id in ('customfield_10910')
        and fo.field_option_name is not null
),

contractor_name as (
    select
        ifh.issue_id,
        ifh.value as contractor_name
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10213')
        and ifh.value is not null
),

amount_to_be_refunded as (
    select
        ifh.issue_id,
        ifh.value as amount_to_be_refunded
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10745')
        and ifh.value is not null
),

organization_id as (
    select
        ifh.issue_id,
        ifh.value as organization_id
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_11249')
        and ifh.value is not null
),

contract_oid as (
    select
        ifh.issue_id,
        ifh.value as contract_oid
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10384')
        and ifh.value is not null
),

admin_contract_link as (
    select
        ifh.issue_id,
        ifh.value as admin_contract_link
    from active_issue_field_history as ifh
    where
        ifh.field_id in ('customfield_10678')
        and ifh.value is not null
),

customer_tier as (
    select
        ifh.issue_id,
        fo.field_option_name as customer_tier
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where
        ifh.field_id in ('customfield_11253')
        and ifh.value is not null
),

labels_array as (
    select
        multi2.issue_id,
        array_agg(multi2.value) as labels_array
    from active_issue_multiselect_history as multi2
    where multi2.field_id = 'labels'
    group by 1
),

breach_tags_inserted_at as (
    select
        multi2.issue_id,
        min(iff(multi2.value = 'TPT_Breached', time, null)) as tpt_breached_at,
        min(iff(multi2.value = 'Pending_Requestor_Breached', time, null)) as pending_requestor_breached_at,
        min(iff(multi2.value = 'l3-sla-breached', time, null)) as l3_breached_at
    from issue_multiselect_history_all_labels as multi2
    where multi2.value in ('TPT_Breached', 'Pending_Requestor_Breached', 'l3-sla-breached')
    group by 1
),

product_line_assignment as (
    select
        ifh.issue_id,
        fo.field_option_name as name
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10410'
        and ifh.value is not null
),

payroll_month as (
    select
        ifh.issue_id,
        fo.field_option_name as payroll_month
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10310')
        and ifh.value is not null
),

payroll_year as (
    select
        ifh.issue_id,
        fo.field_option_name as payroll_year
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10903')
        and ifh.value is not null
),

false_alarm as (
    select
        ifh.issue_id,
        fo.field_option_name as was_this_false_alarm
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10835')
        and ifh.value is not null
),

zd_escalator as (
    select
        ifh.issue_id,
        ifh.value,
        u.name as zd_escalator,
        u.support_team_lead as zd_escalator_team,
        u.pod_affiliation as zd_escalator_pod,
        u.user_age as zd_escalator_age
    from
        active_issue_field_history as ifh
        left join {{ ref('stg_zendesk_support_deel__users') }} as u
            on u.user_id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10879')
        and ifh.value is not null
),

payroll_product_area as (
    select
        ifh.issue_id,
        fo.field_option_name as payroll_product_area
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where ifh.field_id in ('customfield_10938')
),

gp_area as (
    select
        ifh.issue_id,
        fo.field_option_name as global_payroll_area
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_11225')
        and ifh.value is not null
),

gp_category as (
    select
        ifh.issue_id,
        fo.field_option_name as main_category_global_payroll
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_10777')
        and ifh.value is not null
),

gp_require_deployement as (
    select
        ifh.issue_id,
        fo.field_option_name as does_the_fix_require_deployment
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_11226')
        and ifh.value is not null
),

components_health_design_system as (
    select
        ifh.issue_id,
        fo.field_option_name as components_health
    from
        issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_12384')
        and ifh.is_active = true
        and ifh.value is not null
),

components_figma_deel_ui_documentation_status_design_system as (
    select
        ifh.issue_id,
        max(case when ifh.field_id = 'customfield_12452' then fo.field_option_name end) as des_figma_status,
        max(case when ifh.field_id = 'customfield_12453' then fo.field_option_name end) as des_deel_ui_status,
        max(case when ifh.field_id = 'customfield_12454' then fo.field_option_name end) as des_documentation_status
    from
        active_issue_field_history ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id in ('customfield_12454', 'customfield_12452','customfield_12453')
        and ifh.value is not null
    group by 1
),

sla_target_end as (
    select
        ji.issue_id,
        ifh.value as sla_target_end
    from -- noqa: PRS
        issue as ji
        join active_issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
    where
        ifh.field_id in ('customfield_10023')
),

gm_contract_id as (
    select
        ifh.issue_id,
        ifh.value as gm_contract_id
    from
        active_issue_field_history as ifh
    where
        ifh.field_id = 'customfield_12520'
        and ifh.value is not null
),

gm_country as (
    select
        ifh.issue_id,
        fo.field_option_name as gm_country
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_11145'
        and ifh.value is not null
),

gm_visa_type as (
    select
        multi2.issue_id,
        array_agg(fo.field_option_name) as gm_visa_type_array
    from
        active_issue_multiselect_history as multi2
        left join field_option as fo
            on fo.id::string = multi2.value::string
    where multi2.field_id = 'customfield_12541'
    group by 1
),

gm_internal_visa as (
    select
        ifh.issue_id,
        fo.field_option_name as gm_internal_visa
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12545'
        and ifh.value is not null
),

gm_visa_issuance_date as (
    select
        ji.issue_id,
        ifh.value as gm_visa_issuance_date
    from
        issue as ji
        left join active_issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
    where ifh.field_id = 'customfield_11108'
),

gm_visa_expiration_date as (
    select
        ji.issue_id,
        ifh.value as gm_visa_expiration_date
    from
        issue as ji
        left join active_issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
    where ifh.field_id = 'customfield_11109'
),

gm_pa_fee_invoice_issued_date as (
    select
        ji.issue_id,
        ifh.value as gm_pa_fee_invoice_issued_date
    from
        issue as ji
        left join active_issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
    where ifh.field_id = 'customfield_11192'
),

gm_dep_fee_invoice_issued_date as (
    select
        ji.issue_id,
        ifh.value as gm_dep_fee_invoice_issued_date
    from
        issue as ji
        left join active_issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
    where ifh.field_id = 'customfield_11193'
),

gm_gov_fee_invoice_issued_date as (
    select
        ji.issue_id,
        ifh.value as gm_gov_fee_invoice_issued_date
    from
        issue as ji
        left join active_issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
    where ifh.field_id = 'customfield_11194'
),

gm_doc_fee_invoice_issued_date as (
    select
        ji.issue_id,
        ifh.value as gm_doc_fee_invoice_issued_date
    from
        issue as ji
        left join active_issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
    where ifh.field_id = 'customfield_11195'
),

gm_cancellation_fee_invoice_issued_date as (
    select
        ji.issue_id,
        ifh.value as gm_cancellation_fee_invoice_issued_date
    from
        issue as ji
        left join active_issue_field_history as ifh
            on ji.issue_id = ifh.issue_id
    where ifh.field_id = 'customfield_11196'
),

escalation_onhold_on_other_team as (
    select
        ifh.issue_id,
        fo.field_option_name as escalation_onhold_on_other_team
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_11145'
        and ifh.value is not null
),

rr_department as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_department
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10125'
        and ifh.value is not null
),

rr_what_kind_of_op_risk as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_what_kind_of_op_risk
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10288'
        and ifh.value is not null
),

rr_data_breach_has_occured as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_data_breach_has_occured
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10294'
        and ifh.value is not null
),

rr_kind_of_third_party_risk as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_kind_of_third_party_risk
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10289'
        and ifh.value is not null
),

rr_kind_of_tech_risk as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_kind_of_tech_risk
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10290'
        and ifh.value is not null
),

rr_kind_of_data_risk as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_kind_of_data_risk
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10291'
        and ifh.value is not null
),



rr_kind_of_regulotaroy_risk as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_kind_of_regulotaroy_risk
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10293'
        and ifh.value is not null
),

rr_kind_of_data_breach as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_kind_of_data_breach
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10295'
        and ifh.value is not null
),

rr_description_of_impact as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_description_of_impact
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10298'
        and ifh.value is not null
),

rr_usd_amount_financial_impact as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_usd_amount_financial_impact
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10299'
        and ifh.value is not null
),

rr_number_of_users_affected as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_number_of_users_affected
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10301'
        and ifh.value is not null
),

rr_impact_type as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_impact_type
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10297'
        and ifh.value is not null
),

rr_risk_severity as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_risk_severity
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10283'
        and ifh.value is not null
),

rr_risk_probability as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_risk_probability
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_11356'
        and ifh.value is not null
),

rr_actions_taken_to_remedy as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_actions_taken_to_remedy
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10303'
        and ifh.value is not null
),

rr_describe_actions_taken as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_describe_actions_taken
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10304'
        and ifh.value is not null
),

rr_describe_planned_actions as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_describe_planned_actions
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10305'
        and ifh.value is not null
),


rr_final_risk_event_score as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_final_risk_event_score
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12408'
        and ifh.value is not null
),


rr_final_risk_event_score as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_final_risk_event_score
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12408'
        and ifh.value is not null
),

rr_product_area as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_product_area
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10204'
        and ifh.value is not null
),

rr_risk_type as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_risk_type
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_10282'
        and ifh.value is not null
),

rr_mass_terminations as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_mass_terminations
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12436'
        and ifh.value is not null
),

rr_risk_owner_name as (
    select
        ifh.issue_id,
        u.user_name as rr_risk_owner_name
    from
        active_issue_field_history as ifh
        left join jira_user as u
            on ifh.value::string = u.id::string
    where
        ifh.field_id = 'customfield_12478'
        and ifh.value is not null
),

rr_risk_manager_name as (
    select
        ifh.issue_id,
        u.user_name as rr_risk_manager_name
    from
        active_issue_field_history as ifh
        left join jira_user as u
            on ifh.value::string = u.id::string
    where
        ifh.field_id = 'customfield_12479'
        and ifh.value is not null
),

rr_team as (
    select
        ifh.issue_id,
        fo.field_option_name as rr_team
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where
        ifh.field_id = 'customfield_12655'
        and ifh.value is not null
),

rr_slack_channel as (
    select
        ifh.issue_id,
        ifh.value as rr_slack_channel
    from
        active_issue_field_history as ifh
    where
        ifh.field_id = 'customfield_11088'
        and ifh.value is not null
),

rr_due_date as (
    select
        ifh.issue_id,
        ifh.value as rr_due_date
    from
        active_issue_field_history as ifh
    where
        ifh.field_id = 'customfield_10767'
        and ifh.value is not null
),

issue_onhold_on_other_team as (
    select
        ifh.issue_id,
        fo.field_option_name as onhold_on_other_team
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id = ifh.value
    where ifh.field_id in ('customfield_11025')
),

issue_ever_onhold_on_3rd_party as (
    select
        ifh.issue_id,
        true as was_ever_onhold_on_3rd_party
    from
        issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where ifh.field_id in ('customfield_11025')
        and fo.field_option_name = '3rd Party'
    group by 1
),

manual_redlines_ea_change_required as (
    select
        ifh.issue_id,
        fo.field_option_name as manual_redlines_ea_change_required
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12411'
        and ifh.value is not null
),

issue_ever_3rd_party_enquiry as (
    select
        jc.issue_id,
        true as was_ever_on_3rd_party_enquiry_status
    from
        int_jira_changelogs as jc
    where jc.status_update = 'Enquiry'
    group by 1
),

cxaa_request_type as (
    select
        ifh.issue_id,
        fo.field_option_name as cxaa_request_type
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12692'
),

cxaa_root_cause as (
    select
        ifh.issue_id,
        fo.field_option_name as cxaa_root_cause
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12704'
),

cxaa_root_cause_comment as (
    select
        ifh.issue_id,
        fo.field_option_name as cxaa_root_cause_comment
    from
        active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where
        ifh.field_id = 'customfield_12705'
),

product_feedback as (
    select
        ifh.issue_id,
        min(iff(ifh.field_id = 'customfield_12721', ifh.value, null)) as pf_client,
        min(iff(ifh.field_id = 'customfield_12862', ifh.value, null)) as pf_client_admin_link,
        min(iff(ifh.field_id = 'customfield_12722', ifh.value, null)) as pf_client_tier,
        min(iff(ifh.field_id = 'customfield_12864', ifh.value, null)) as pf_client_arr,
        min(iff(ifh.field_id = 'customfield_12730', fo.field_option_name, null)) as pf_churn_risk_score,
        min(iff(ifh.field_id = 'customfield_12731', ifh.value, null)) as pf_churn_risk_justification,
        min(iff(ifh.field_id = 'description', ifh.value, null)) as pf_description,
        min(iff(ifh.field_id = 'customfield_12726', ifh.value, null)) as pf_desired_solution,
        min(iff(ifh.field_id = 'customfield_12725', fo.field_option_name, null)) as pf_csm_piority_score,
        min(iff(ifh.field_id = 'customfield_12727', ifh.value, null)) as pf_csm_piority_justification,
        min(iff(ifh.field_id = 'customfield_12732', fo.field_option_name, null)) as pf_product_vertical,
        min(iff(ifh.field_id = 'customfield_12733', fo.field_option_name, null)) as pf_business_unit,
        min(iff(ifh.field_id = 'customfield_12734', ifh.value, null)) as pf_feature_location,
        min(iff(ifh.field_id = 'customfield_12735', ifh.value, null)) as pf_possible_disadvantages,
        min(iff(ifh.field_id = 'customfield_12737', ifh.value, null)) as pf_jira_zd_link,
        min(iff(ifh.field_id = 'customfield_12738', ifh.value, null)) as pf_growth_opp,
        min(iff(ifh.field_id = 'duedate', ifh.value, null)) as pf_due_date,
        min(iff(ifh.field_id = 'customfield_12894', ifh.value, null)) as pf_timestamp,
        min(iff(ifh.field_id = 'customfield_12915', fo.field_option_name, null)) as pf_reporter_team
        from
            active_issue_field_history as ifh
            left join field_option as fo
                on fo.id::string = ifh.value::string
    where ifh.field_id in ('customfield_12721', 'customfield_12862', 'customfield_12722', 'customfield_12864', 'customfield_12730', 'customfield_12731', 'description', 'customfield_12726', 'customfield_12725', 'customfield_12727', 'customfield_12729', 'customfield_12732', 'customfield_12733', 'customfield_12734', 'customfield_12735', 'customfield_12737', 'customfield_12738', 'duedate', 'customfield_12894', 'customfield_12915')
    group by 1
),

product_feedback2 as (
    select
        imh.issue_id,
        imh.value as pf_product_category
    from
        active_issue_multiselect_history as imh
    where imh.field_id in ('customfield_12729')
),

ops_feedback as (
    select
        ifh.issue_id,
        min(iff(ifh.field_id = 'customfield_12814', fo.field_option_name, null)) as opsf_business_unit,
        min(iff(ifh.field_id = 'customfield_12817', fo.field_option_name, null)) as opsf_churn_risk_score,
        min(iff(ifh.field_id = 'customfield_12890', fo.field_option_name, null)) as opsf_type_of_issue,
        min(iff(ifh.field_id = 'customfield_12918', u.user_name, null)) as opsf_issue_manager,
        min(iff(ifh.field_id = 'customfield_12917', u.user_name, null)) as opsf_issue_owner,
        min(iff(ifh.field_id = 'customfield_12921', fo.field_option_name, null)) as opsf_program,
        min(iff(ifh.field_id = 'customfield_12944', ifh.value, null)) as opsf_simplesat_id,
        min(iff(ifh.field_id = 'customfield_12942', fo.field_option_name, null)) as opsf_nps_issue_type,
        min(iff(ifh.field_id = 'customfield_12943', fo.field_option_name, null)) as opsf_nps_score,
        min(iff(ifh.field_id = 'customfield_12948', ifh.value, null)) as opsf_nps_status,
        min(iff(ifh.field_id = 'customfield_12945', ifh.value, null)) as opsf_nps_user_comment
        from
            active_issue_field_history as ifh
            left join field_option as fo
                on fo.id::string = ifh.value::string
            left join jira_user as u
                on u.id::string = ifh.value::string
    and ifh.field_id in ('customfield_12814', 'customfield_12817', 'customfield_12890', 'customfield_12918', 'customfield_12917', 'customfield_12921', 'customfield_12944', 'customfield_12942', 'customfield_12943', 'customfield_12948', 'customfield_12945')
    group by 1
),

payroll_service_desk as (
    select
        ifh.issue_id,
        min(iff(ifh.field_id = 'customfield_11210', fo.field_option_name, null)) as psd_payroll_root_cause,
        min(iff(ifh.field_id = 'customfield_10940', fo.field_option_name, null)) as psd_initial_ticket_quality
        from
            active_issue_field_history as ifh
        left join field_option as fo
            on fo.id::string = ifh.value::string
    where ifh.field_id in ('customfield_11210', 'customfield_10940')
    group by 1
),

payroll_service_desk2 as (
    select
        multi2.issue_id,
        array_to_string(array_agg(fo.field_option_name), ', ') as psd_quality_label_reason
    from
        active_issue_multiselect_history as multi2
    left join field_option as fo
        on fo.id::string = multi2.value::string
    where multi2.field_id in ('customfield_12981')
    group by 1
),

combine as (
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
        ilsp.created_date_category,
        ilsp.reporter_groups,
        ilsp.form_name,
        bd.name as bug_discovered_on,
        case
            when ilsp.issue_type = 'Epic'
                and e.epic_name is null
                then ilsp.issue_summary
            when e.epic_name is null
                and e1.name is null
                then epic_parent.epic_parent_id_summary
            when e.epic_name is null
                then e1.name
            else e.epic_name
        end as epic_name,
        coalesce(e.epic_value, epic_parent.epic_issue_id) as epic_issue_id,
        iff(ilsp.issue_type = 'Epic', null, coalesce(e.epic_key, e1.epic_key, epic_parent.epic_key)) as epic_key,
        case
            when ilsp.issue_type = 'Epic'
                and e.epic_name is null
                then ilsp.issue_summary
            when e.epic_name is null
                and e1.name is null
                then epic_parent.name
            when e.epic_name is null
                then e1.name
            else e.epic_name
        end as top_epic_name,
        coalesce(epic_parent.top_epic_issue_id, e.issue_id) as top_epic_issue_id,
        iff(ilsp.issue_type = 'Epic', null, coalesce(epic_parent.top_epic_key, e.epic_key, e1.epic_key)) as top_epic_key,
        com.has_code_changes,
        cat.issue_category,
        case
            when th.team_handling in ('DEV', 'Infra', 'Admin Team')
            then 'DEV'
            else th.team_handling
        end as team_handling,
        osth.oshd_team_handling,
        sp.story_points,
        es.status_update as was_escalated,
        rs.times_reopened,
        tsd.ticket_start_date,
        kpi.target_kpi,
        tsz.ticket_size,
        imf.impact_field,
        tta.first_assigned_at,
        datediff('hours',ilsp.created_at,ilsp.resolved_at) as hours_to_resolution,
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
            when ilsp.project_name in ('CS-DEV') and th.team_handling = 'Contract Team' and es.status_update = 'Escalated'
                then 'CS-DEV Contracts'
            when ilsp.project_name in ('CS-DEV') and th.team_handling = 'EOR Team' and es.status_update = 'Escalated'
                then 'CS-DEV EOR'
            when ilsp.project_name in ('CS-DEV') and th.team_handling = 'Admin Team' and es.status_update = 'Escalated'
                then 'CS-DEV Admin'
            when ilsp.project_name in ('CS-DEV') and th.team_handling = 'Integrations Team' and es.status_update = 'Escalated'
                then 'CS-DEV Integrations'
            when ilsp.project_name in ('CS-DEV') and th.team_handling = 'Payments Team' and es.status_update = 'Escalated'
                then 'CS-DEV Payments'
        end as product_bug_type,
        case
            when ilsp.project_name in ('CS-DEV', 'OSHD')
                and ilsp.issue_type in ('Bug', 'TechOps - Product Bug Reporting & Technical Operations Request', 'Fintech Service Desk')
                and com.has_code_changes = 1
            then 'CS Production Bug'
            --else null
        end as production_bug,
        cnr.value as client_name_requester,
        coalesce(lrt.name,lrs.legal_summary_type) as legal_request_type,
        inre.name as incorrectly_requested,
        ct.name as corresponding_type_of_this_request,
        dr.name as decline_reason,
        lar.assigned_region_legal,
        case
            when ilsp.resolved_at is null
            then timestampdiff(day,ilsp.created_at,current_date())
        end as days_open,
        coalesce(ce1.contractor_email1, ce2.contractor_email2) as contractor_email,
        case
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, ort2.value) ilike '%TechOps%') and (coalesce(ilsp.issue_type, ort2.value) not in ('TechOps - Deposit Refunds'))
                then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, ort2.value) like any('%EX%', '%HRX%'))
                then 'Employee Experience Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, ort2.value) ilike '%Fintech%' and coalesce(ilsp.issue_type, ort2.value) not ilike '%FinTech - FinCrime%')
                then 'Fintech Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, ort2.value) ilike '%FinTech - FinCrime%'
                then 'FinCrime Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, ort2.value) ilike '%Core Operations%' or ilsp.issue_type in ('TechOps - Deposit Refunds'))
                then 'Core Operations Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, ort2.value) ilike '%Expansion Operations%'
                then 'Expansion Operations Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, ort2.value) ilike '%Legal%' and coalesce(ilsp.issue_type, ort2.value) != 'Legal - GDPR, Privacy and Compliance'
                then 'Legal Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, ort2.value) = 'Legal - GDPR, Privacy and Compliance'
                then 'Data Privacy Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, ort2.value) ilike '%Immigration and Mobility%'
                then 'Immigration and Mobility Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, ort2.value) ilike '%Customer Success %'
                then 'Customer Success Service Desk'
        end as ops_service_help_desk_subgroup,
        sst.sla_starting_timer,
        sst.sla_starting_timer_category,
        frt.first_response_time,
        tow.team_owning_the_request,
        coalesce(a.number_of_assignees,0) as number_of_assignees,
        coalesce(frt.number_of_comments,0) as number_of_comments,
        lc.last_comment_date,
        lfu.last_field_update_date,
        neot.oshd_tier,
        noto.product_team_owning_oshd_issue,
        nogc.oshd_cause,
        non.oshd_notes,
        noisc.oshd_issue_sub_category,
        pot.payments_oshd_tier,
        piot.payin_oshd_tier,
        uot.payin_oshd_tier_3,
        uot.payout_oshd_tier_3,
        uot.deel_advance_oshd_tier_3,
        uot.deel_card_oshd_tier_3,
        uot.deel_undefined_card_and_advance_oshd_tier_3,
        poot.payout_oshd_tier,
        dcot.deel_card_oshd_tier,
        daot.deel_advance_oshd_tier,
        oot.onboarding_oshd_tier,
        plot.platform_oshd_tier,
        ccot.contracts_core_oshd_tier,
        eot.extra_oshd_tier,
        sot.shield_oshd_tier,
        iot.integrations_oshd_tier,
        aot.api_oshd_tier,
        eort.eor_oshd_tier,
        sub.name as oshd_subcategory,
        sub2.name as oshd_subcategory_2,
        ogt.name as oshd_gap_type,
        coalesce(oib.is_bug, false) as oshd_is_bug,
        lsu.last_status_updated_by_user,
        ilsp.is_reporter_employee_experience,
        ec.employment_country,
        dupi.vitally_id as deel_user_profile_id,
        dupi.admin_link_to_the_profile,
        ort2.value as request_type_v2,
        wp.withdrawal_provider,
        wc.withdrawal_currency,
        emc.eor_main_category,
        wil.what_is_lacking_escalation_reason,
        wil.what_is_lacking_author_name,
        wto.what_type_of_access_is_required,
        wto.what_type_of_access_is_required_author_name,
        rho.reasons_for_handover,
        rho.reasons_for_handover_author_name,
        laba.labels_array,
        cn.contractor_name,
        atbr.amount_to_be_refunded,
        pla.name as product_line_assignment,
        pm.payroll_month,
        py.payroll_year,
        fa.was_this_false_alarm,
        ze.zd_escalator,
        ze.zd_escalator_team,
        ze.zd_escalator_pod,
        ze.zd_escalator_age,
        grd.release_date,
        grs.release_status,
        grp.release_pm,
        gpo.product_ops,
        grt.release_tier,
        grpa.release_product_area,
        gry.release_type,
        gri.gtm_item,
        gfi.financial_implications,
        gcfi.caused_by_issue_financial_implications,
        gs.stakeholders,
        cbi.caused_by_issue_ids,
        cbi.caused_by_issue_keys,
        cbi.caused_by_issue_statuses,
        cbci.ct_child_issues,
        cbci.ct_closed_child_issues,
        alc.all_countries,
        isr.is_customer_request,
        ppa.payroll_product_area,
        gpa.global_payroll_area,
        gpc.main_category_global_payroll,
        gprd.does_the_fix_require_deployment,
        ear.ea_redlines,
        case
            when ilsp.issue_type = 'Legal - EA/Redline' and ilsp.reporter_name = 'Deel Platform Bot' then 'on_platform'
            when ilsp.issue_type = 'Legal - EA/Redline' and (mrecr.manual_redlines_ea_change_required = 'Yes' or mrecr.manual_redlines_ea_change_required is null) then 'off_platform'
            when ear.ea_redlines = 'Yes' then 'off_platform'
        end as redlining_type,
        case
            when ilsp.issue_type = 'Legal - EA/Redline' and ilsp.reporter_name != 'Deel Platform Bot' and mrecr.manual_redlines_ea_change_required = 'Yes' and tow.team_owning_the_request = 'HR Experience' then 'Level 3 - Escalated to HRX'
            when ilsp.issue_type = 'Legal - EA/Redline' and ilsp.reporter_name != 'Deel Platform Bot' and mrecr.manual_redlines_ea_change_required = 'Yes' then 'Level 2 - EA change required'
            when ilsp.issue_type = 'Legal - EA/Redline' and ilsp.reporter_name != 'Deel Platform Bot' then 'Level 1 - Manual redline request'
        end as off_platform_redlining_level,
        acl.admin_contract_link,
        substring(regexp_substr(acl.admin_contract_link, 'https://admin.deel.network/contracts\\W+\\w+'), len('https://admin.deel.network/contracts/')+1) as contract_oid,
        case
            --when oid.organization_id is not null then oid.organization_id
            when ilsp.issue_description not ilike '%admin.deel.training%' and labels_array::text ilike '%Redlining%'
                then substring(regexp_substr(ilsp.issue_description, 'https://admin.deel.network/organizations\\W+\\w+'), len('https://admin.deel.network/organizations/')+1)
        end as ea_redlining_organization_id,
        case
            --when coid.contract_oid is not null then coid.contract_oid
            when ilsp.issue_description not ilike '%admin.deel.training%' and labels_array::text ilike '%Redlining%'
                then substring(regexp_substr(ilsp.issue_description, 'https://admin.deel.network/contracts\\W+\\w+'), len('https://admin.deel.network/contracts/')+1)
        end as ea_redlining_contract_oid,
        ilsp.issue_domain,
        iff(laba.labels_array::text ilike '%escalated-l3%', true, false) as is_l3_escalated,
        cti.customer_tier,
        ch.components_health,
        fsds.des_figma_status,
        fsds.des_deel_ui_status,
        fsds.des_documentation_status,
        ste.sla_target_end::timestamp as sla_target_end,
        gci.gm_contract_id,
        gmc.gm_country,
        gmvt.gm_visa_type_array,
        giv.gm_internal_visa,
        gmvid.gm_visa_issuance_date,
        gmved.gm_visa_expiration_date,
        gmpiid.gm_pa_fee_invoice_issued_date,
        gmdiid.gm_dep_fee_invoice_issued_date,
        gmdociid.gm_doc_fee_invoice_issued_date,
        gmciid.gm_cancellation_fee_invoice_issued_date,
        eoot.escalation_onhold_on_other_team,
        rrd.rr_department,
        rrw.rr_what_kind_of_op_risk,
        rrdb.rr_data_breach_has_occured,
        rrtp.rr_kind_of_third_party_risk,
        rrtr.rr_kind_of_tech_risk,
        rrdr.rr_kind_of_data_risk,
        rrgr.rr_kind_of_regulotaroy_risk,
        rrkdb.rr_kind_of_data_breach,
        rrdi.rr_description_of_impact,
        rrusd.rr_usd_amount_financial_impact,
        rrnu.rr_number_of_users_affected,
        rrit.rr_impact_type,
        rrrs.rr_risk_severity,
        rrrp.rr_risk_probability,
        rrat.rr_actions_taken_to_remedy,
        rrdat.rr_describe_actions_taken,
        rrdpa.rr_describe_planned_actions,
        free.rr_final_risk_event_score,
        rrrmn.rr_risk_manager_name,
        rrron.rr_risk_owner_name,
        rrmt.rr_mass_terminations,
        rrrt.rr_risk_type,
        rrpa.rr_product_area,
        rrteam.rr_team,
        rrsc.rr_slack_channel,
        rrdd.rr_due_date,
        ohot.onhold_on_other_team,
        ieoh.was_ever_onhold_on_3rd_party,
        ieen.was_ever_on_3rd_party_enquiry_status,
        mrecr.manual_redlines_ea_change_required,
        ilsp.l2_and_l3_main_or_sub_category,
        spt.sop_team,
        seto.sop_escalate_to,
        cxrt.cxaa_request_type,
        cxrc.cxaa_root_cause,
        cxrcc.cxaa_root_cause_comment,
        bti.tpt_breached_at,
        bti.pending_requestor_breached_at,
        bti.l3_breached_at,
        pfb.pf_client,
        pfb.pf_client_admin_link,
        pfb.pf_client_tier,
        pfb.pf_client_arr,
        pfb.pf_churn_risk_score,
        pfb.pf_churn_risk_justification,
        pfb.pf_description,
        pfb.pf_desired_solution,
        pfb.pf_csm_piority_score,
        pfb.pf_csm_piority_justification,
        pfb.pf_product_vertical,
        pfb.pf_business_unit,
        pfb.pf_feature_location,
        pfb.pf_possible_disadvantages,
        pfb.pf_jira_zd_link,
        pfb.pf_growth_opp,
        pfb.pf_due_date,
        pfb.pf_timestamp,
        pfb.pf_reporter_team,
        pfb2.pf_product_category,
        opsfb.opsf_business_unit,
        opsfb.opsf_churn_risk_score,
        opsfb.opsf_type_of_issue,
        opsfb.opsf_issue_manager,
        opsfb.opsf_issue_owner,
        opsfb.opsf_program,
        opsfb.opsf_simplesat_id,
        opsfb.opsf_nps_issue_type,
        opsfb.opsf_nps_score,
        opsfb.opsf_nps_status,
        opsfb.opsf_nps_user_comment,
        psd.psd_payroll_root_cause,
        psd.psd_initial_ticket_quality,
        psd2.psd_quality_label_reason,
        itfeog.is_this_for_eor_or_gp

    from
        issues as ilsp
        left join bug_discovery as bd
            on ilsp.issue_id = bd.issue_id
        left join epic as e
            on ilsp.issue_id = e.issue_id
        left join epic1 as e1
            on ilsp.issue_id = e1.issue_id
        left join epic_parent1 as epic_parent
            on ilsp.issue_id = epic_parent.issue_id
        left join commits_pr as com
            on ilsp.issue_id = com.issue_id
        left join team_handling as th
            on ilsp.issue_id = th.issue_id
        left join new_oshd_tier as neot
            on ilsp.issue_id = neot.issue_id
        left join new_oshd_product_team_owning_issue as noto
            on ilsp.issue_id = noto.issue_id
        left join new_oshd_gap_cause as nogc
            on ilsp.issue_id = nogc.issue_id
        left join new_oshd_notes as non
            on ilsp.issue_id = non.issue_id
        left join new_oshd_issue_sub_category as noisc
            on ilsp.issue_id = noisc.issue_id
        left join payments_oshd_tier as pot
            on ilsp.issue_id = pot.issue_id
        left join payin_oshd_tier as piot
            on ilsp.issue_id = piot.issue_id
        left join updated_oshd_tiers as uot
            on ilsp.issue_id = uot.issue_id
        left join payout_oshd_tier as poot
            on ilsp.issue_id = poot.issue_id
        left join deel_card_oshd_tier as dcot
            on ilsp.issue_id = dcot.issue_id
        left join deel_advance_oshd_tier as daot
            on ilsp.issue_id = daot.issue_id
        left join onboarding_oshd_tier as oot
            on ilsp.issue_id = oot.issue_id
        left join platform_oshd_tier as plot
            on ilsp.issue_id = plot.issue_id
        left join contracts_core_oshd_tier as ccot
            on ilsp.issue_id = ccot.issue_id
        left join extra_oshd_tier as eot
            on ilsp.issue_id = eot.issue_id
        left join shield_oshd_tier as sot
            on ilsp.issue_id = sot.issue_id
        left join integrations_oshd_tier as iot
            on ilsp.issue_id = iot.issue_id
        left join api_oshd_tier as aot
            on ilsp.issue_id = aot.issue_id
        left join eor_oshd_tier as eort
            on ilsp.issue_id = eort.issue_id
        left join oshd_team_handling as osth
            on ilsp.issue_id = osth.issue_id
        left join escalated as es
            on ilsp.issue_id = es.issue_id
        left join story_points as sp
            on ilsp.issue_id = sp.issue_id
        left join reopened_status as rs
            on ilsp.issue_id = rs.issue_id
        left join category_of_the_issue as cat
            on ilsp.issue_id = cat.issue_id
        left join time_to_assign tta
            on tta.issue_id = ilsp.issue_id
        left join client_name_request cnr
            on cnr.issue_id = ilsp.issue_id
        left join ticket_start_date as tsd
            on ilsp.issue_id = tsd.issue_id
        left join impact_field as imf
            on ilsp.issue_id = imf.issue_id
        left join target_kpi as kpi
            on ilsp.issue_id = kpi.issue_id
        left join ticket_size as tsz
            on ilsp.issue_id = tsz.issue_id
        left join legal_request_summary lrs
            on lrs.issue_id = ilsp.issue_id
        left join legal_request_type lrt
            on lrt.issue_id = ilsp.issue_id
        left join incorrectly_requested as inre
            on inre.issue_id = ilsp.issue_id
        left join corresponding_type_of_this_request as ct
            on ct.issue_id = ilsp.issue_id
        left join decline_reason as dr
            on dr.issue_id = ilsp.issue_id
        left join ticket_legal_region lar
            on lar.issue_id = ilsp.issue_id
        left join contractor_email1 ce1
            on ce1.issue_id = ilsp.issue_id
        left join contractor_email2 ce2
            on ce2.issue_id = ilsp.issue_id
        left join sla_starting_timer as sst
            on sst.issue_id = ilsp.issue_id
        left join first_response_time as frt
            on frt.issue_id = ilsp.issue_id
        left join team_owner as tow
            on tow.issue_id = ilsp.issue_id
        left join assignees as a
            on a.issue_id = ilsp.issue_id
        left join last_comment as lc
            on lc.issue_id = ilsp.issue_id
        left join last_field_update as lfu
            on lfu.issue_id = ilsp.issue_id
        left join oshd_subcategory as sub
            on sub.issue_id = ilsp.issue_id
        left join oshd_subcategory_2 as sub2
            on sub2.issue_id = ilsp.issue_id
        left join oshd_gap_type as ogt
            on ogt.issue_id = ilsp.issue_id
        left join oshd_is_bug as oib
            on oib.issue_id = ilsp.issue_id
        left join last_status_update as lsu
            on lsu.issue_id = ilsp.issue_id
        left join employment_country as ec
            on ec.issue_id = ilsp.issue_id
        left join deel_user_profile_id as dupi
            on dupi.issue_id = ilsp.issue_id
        left join oshd_request_type2 as ort2
            on ort2.issue_id = ilsp.issue_id
        left join withdrawal_provider as wp
            on wp.issue_id = ilsp.issue_id
        left join eor_main_category as emc
            on emc.issue_id = ilsp.issue_id
        left join withdrawal_currency as wc
            on wc.issue_id = ilsp.issue_id
        left join what_is_lacking as wil
            on wil.issue_id = ilsp.issue_id
        left join what_type_of_access_is_required as wto
            on wto.issue_id = ilsp.issue_id
        left join reasons_for_handover as rho
            on rho.issue_id = ilsp.issue_id
        left join labels_array as laba
            on laba.issue_id = ilsp.issue_id
        left join contractor_name as cn
            on cn.issue_id = ilsp.issue_id
        left join amount_to_be_refunded as atbr
            on atbr.issue_id = ilsp.issue_id
        left join product_line_assignment as pla
            on pla.issue_id = ilsp.issue_id
        left join payroll_month as pm
            on pm.issue_id = ilsp.issue_id
        left join payroll_year as py
            on py.issue_id = ilsp.issue_id
        left join false_alarm as fa
            on fa.issue_id = ilsp.issue_id
        left join zd_escalator as ze
            on ze.issue_id = ilsp.issue_id
        left join gtm_release_date as grd
            on grd.issue_id = ilsp.issue_id
        left join gtm_release_status as grs
            on grs.issue_id = ilsp.issue_id
        left join gtm_release_pm as grp
            on grp.issue_id = ilsp.issue_id
        left join gtm_product_ops as gpo
            on gpo.issue_id = ilsp.issue_id
        left join gtm_release_tier as grt
            on grt.issue_id = ilsp.issue_id
        left join gtm_release_product_area as grpa
            on grpa.issue_id = ilsp.issue_id
        left join gtm_release_type as gry
            on gry.issue_id = ilsp.issue_id
        left join gtm_release_item as gri
            on gri.issue_id = ilsp.issue_id
        left join gtm_financial_implications as gfi
            on gfi.issue_id = ilsp.issue_id
        left join gtm_caused_by_issue_financial_implications as gcfi
            on gcfi.issue_id = ilsp.issue_id
        left join gtm_stakeholders as gs
            on gs.issue_id = ilsp.issue_id
        left join gtm_caused_by_issue as cbi
            on cbi.issue_id = ilsp.issue_id
        left join gtm_caused_by_child_issue as cbci
            on cbci.child_issue_id = ilsp.issue_id
        left join all_countries as alc
            on alc.issue_id = ilsp.issue_id
        left join is_customer_request as isr
            on isr.issue_id = ilsp.issue_id
        left join payroll_product_area as ppa
            on ppa.issue_id = ilsp.issue_id
        left join gp_area as gpa
            on ilsp.issue_id = gpa.issue_id
        left join gp_category as gpc
            on ilsp.issue_id = gpc.issue_id
        left join gp_require_deployement as gprd
            on ilsp.issue_id = gprd.issue_id
        left join ea_redlines ear
            on ilsp.issue_id = ear.issue_id
        --left join issue_domain as ido
        --    on ilsp.issue_id = ido.issue_id
        left join admin_contract_link as acl
            on ilsp.issue_id = acl.issue_id
        left join organization_id as oid
            on ilsp.issue_id = oid.issue_id
        left join contract_oid as coid
            on ilsp.issue_id = coid.issue_id
        left join customer_tier as cti
            on ilsp.issue_id = cti.issue_id
        left join components_health_design_system as ch
            on ch.issue_id = ilsp.issue_id
        left join components_figma_deel_ui_documentation_status_design_system as fsds
            on fsds.issue_id = ilsp.issue_id
        left join sla_target_end as ste
            on ste.issue_id = ilsp.issue_id
        left join gm_contract_id as gci
            on gci.issue_id = ilsp.issue_id
        left join gm_country as gmc
            on gmc.issue_id = ilsp.issue_id
        left join gm_visa_type as gmvt
            on gmvt.issue_id = ilsp.issue_id
        left join gm_internal_visa as giv
            on giv.issue_id = ilsp.issue_id
        left join gm_visa_issuance_date as gmvid
            on gmvid.issue_id = ilsp.issue_id
        left join gm_visa_expiration_date as gmved
            on gmved.issue_id = ilsp.issue_id
        left join gm_pa_fee_invoice_issued_date as gmpiid
            on gmpiid.issue_id = ilsp.issue_id
        left join gm_dep_fee_invoice_issued_date as gmdiid
            on gmdiid.issue_id = ilsp.issue_id
        left join gm_doc_fee_invoice_issued_date as gmdociid
            on gmdociid.issue_id = ilsp.issue_id
        left join gm_cancellation_fee_invoice_issued_date as gmciid
            on gmciid.issue_id = ilsp.issue_id
        left join escalation_onhold_on_other_team as eoot
            on eoot.issue_id = ilsp.issue_id
        left join rr_department as rrd
                on rrd.issue_id = ilsp.issue_id
        left join rr_what_kind_of_op_risk as rrw
                on rrw.issue_id = ilsp.issue_id
        left join rr_data_breach_has_occured as rrdb
                on rrdb.issue_id = ilsp.issue_id
        left join rr_kind_of_third_party_risk as rrtp
                on rrtp.issue_id = ilsp.issue_id
        left join rr_kind_of_tech_risk as rrtr
                on rrtr.issue_id = ilsp.issue_id
        left join rr_kind_of_data_risk as rrdr
                on rrdr.issue_id = ilsp.issue_id
        left join rr_kind_of_regulotaroy_risk as rrgr
                on rrgr.issue_id = ilsp.issue_id
        left join rr_kind_of_data_breach as rrkdb
                on rrkdb.issue_id = ilsp.issue_id
        left join rr_description_of_impact as rrdi
                on rrdi.issue_id = ilsp.issue_id
        left join rr_usd_amount_financial_impact as rrusd
                on rrusd.issue_id = ilsp.issue_id
        left join rr_number_of_users_affected as rrnu
                on rrnu.issue_id = ilsp.issue_id
        left join rr_impact_type as rrit
                on rrit.issue_id = ilsp.issue_id
        left join rr_risk_severity as rrrs
                on rrrs.issue_id = ilsp.issue_id
        left join rr_risk_probability as rrrp
                on rrrp.issue_id = ilsp.issue_id
        left join rr_actions_taken_to_remedy as rrat
                on rrat.issue_id = ilsp.issue_id
        left join rr_describe_actions_taken as rrdat
                on rrdat.issue_id = ilsp.issue_id
        left join rr_describe_planned_actions as rrdpa
                on rrdpa.issue_id = ilsp.issue_id
        left join rr_final_risk_event_score as free
                on free.issue_id = ilsp.issue_id
        left join rr_risk_manager_name as rrrmn
                on rrrmn.issue_id = ilsp.issue_id
        left join rr_risk_owner_name as rrron
                on rrron.issue_id = ilsp.issue_id
        left join rr_mass_terminations as rrmt
                on rrmt.issue_id = ilsp.issue_id
        left join rr_risk_type as rrrt
                on rrrt.issue_id = ilsp.issue_id
        left join rr_product_area as rrpa
                on rrpa.issue_id = ilsp.issue_id
        left join rr_team as rrteam
                on rrteam.issue_id = ilsp.issue_id
        left join issue_onhold_on_other_team as ohot
                on ohot.issue_id = ilsp.issue_id
        left join issue_ever_onhold_on_3rd_party as ieoh
                on ieoh.issue_id = ilsp.issue_id
        left join issue_ever_3rd_party_enquiry as ieen
                on ieen.issue_id = ilsp.issue_id
        left join manual_redlines_ea_change_required as mrecr
                on mrecr.issue_id = ilsp.issue_id
        --left join sop_l2_escalation_subcategory as l2sub
        --        on l2sub.issue_id = ilsp.issue_id
        left join sop_team as spt
                on spt.issue_id = ilsp.issue_id
        left join rr_slack_channel as rrsc
                on rrsc.issue_id = ilsp.issue_id
        left join rr_due_date as rrdd
                on rrdd.issue_id = ilsp.issue_id
        left join cxaa_request_type as cxrt
                on cxrt.issue_id = ilsp.issue_id
        left join cxaa_root_cause as cxrc
                on cxrc.issue_id = ilsp.issue_id
        left join cxaa_root_cause_comment as cxrcc
                on cxrcc.issue_id = ilsp.issue_id
        left join sop_escalate_to as seto
                on seto.issue_id = ilsp.issue_id
        left join breach_tags_inserted_at as bti
                on bti.issue_id = ilsp.issue_id
        left join product_feedback as pfb
                on pfb.issue_id = ilsp.issue_id
        left join product_feedback2 as pfb2
                on pfb2.issue_id = ilsp.issue_id
        left join ops_feedback as opsfb
                on opsfb.issue_id = ilsp.issue_id
        left join payroll_service_desk as psd
                on psd.issue_id = ilsp.issue_id
        left join payroll_service_desk2 as psd2
                on psd2.issue_id = ilsp.issue_id
        left join is_this_for_eor_or_gp as itfeog
                on itfeog.issue_id = ilsp.issue_id
)

select distinct
    issue_id,
    created_at,
    issue_key,
    issue_summary,
    issue_description,
    resolution,
    resolved_at,
    due_date,
    project_key,
    project_name,
    project_category,
    assignee_name,
    assignee_email,
    reporter_id,
    reporter_name,
    reporter_email,
    reporter_groups,
    form_name,
    lead_name,
    user_group_dev,
    priority,
    priority_order,
    status_category,
    status_name,
    issue_type,
    created_date_category,
    bug_discovered_on,
    epic_name,
    epic_issue_id,
    epic_key,
    top_epic_name,
    top_epic_issue_id,
    top_epic_key,
    has_code_changes,
    issue_category,
    case
        when oshd_team_handling in ('Technical Operations') then 'Technical Operations Team'
        when oshd_team_handling in ('FinTech Operations') then 'FinTech Operations Team'
        else oshd_team_handling
    end as oshd_team_handling,
    team_handling,
    coalesce(story_points,1) as story_points,
    was_escalated,
    times_reopened,
    ticket_start_date,
    target_kpi,
    ticket_size,
    impact_field,
    first_assigned_at,
    hours_to_resolution,
    product_bug_type,
    production_bug,
    client_name_requester,
    case
        when legal_request_type in ('Employment Agreements', 'Employment Agreements redlines') then 'Employment Agreements'
        when legal_request_type in ('Master Service Agreements (MSA)', 'MSA Redlines') then 'Master Service Agreements (MSA)'
        when legal_request_type in ('Contractor Agreements', 'Commercial Agreements', 'GDPR, Privacy and Compliance', 'Immigration and Mobility', 'Recruitment Agency Contracts', 'Other') then legal_request_type
        else issue_type
    end as legal_request_type,
    incorrectly_requested,
    corresponding_type_of_this_request,
    decline_reason,
    assigned_region_legal,
    days_open,
    contractor_email,
    ops_service_help_desk_subgroup,
    sla_starting_timer,
    sla_starting_timer_category,
    first_response_time,
    team_owning_the_request,
    number_of_assignees,
    number_of_comments,
    last_comment_date,
    last_field_update_date,
    oshd_tier,
    product_team_owning_oshd_issue,
    oshd_cause,
    oshd_notes,
    oshd_issue_sub_category,
    payments_oshd_tier,
    payin_oshd_tier,
    payin_oshd_tier_3,
    payout_oshd_tier,
    payout_oshd_tier_3,
    deel_card_oshd_tier,
    deel_card_oshd_tier_3,
    deel_advance_oshd_tier,
    deel_advance_oshd_tier_3,
    deel_undefined_card_and_advance_oshd_tier_3,
    onboarding_oshd_tier,
    platform_oshd_tier,
    contracts_core_oshd_tier,
    extra_oshd_tier,
    shield_oshd_tier,
    integrations_oshd_tier,
    api_oshd_tier,
    eor_oshd_tier,
    oshd_subcategory,
    oshd_subcategory_2,
    oshd_gap_type,
    oshd_is_bug,
    last_status_updated_by_user,
    is_reporter_employee_experience,
    employment_country,
    deel_user_profile_id,
    admin_link_to_the_profile,
    request_type_v2,
    withdrawal_provider,
    eor_main_category,
    withdrawal_currency,
    what_is_lacking_escalation_reason,
    what_is_lacking_author_name,
    what_type_of_access_is_required,
    what_type_of_access_is_required_author_name,
    reasons_for_handover,
    reasons_for_handover_author_name,
    labels_array,
    contractor_name,
    amount_to_be_refunded,
    product_line_assignment,
    payroll_month,
    payroll_year,
    was_this_false_alarm,
    zd_escalator,
    zd_escalator_team,
    zd_escalator_pod,
    zd_escalator_age,
    release_date,
    release_status,
    release_pm,
    product_ops,
    release_tier,
    release_product_area,
    release_type,
    gtm_item,
    financial_implications,
    caused_by_issue_financial_implications,
    stakeholders,
    caused_by_issue_ids,
    caused_by_issue_statuses,
    caused_by_issue_keys,
    ct_child_issues,
    ct_closed_child_issues,
    all_countries,
    is_customer_request,
    payroll_product_area,
    global_payroll_area,
    main_category_global_payroll,
    does_the_fix_require_deployment,
    ea_redlines,
    redlining_type,
    admin_contract_link,
    contract_oid,
    ea_redlining_organization_id,
    ea_redlining_contract_oid,
    issue_domain,
    is_l3_escalated,
    customer_tier,
    components_health,
    des_figma_status,
    des_deel_ui_status,
    des_documentation_status,
    sla_target_end,
    gm_contract_id,
    gm_country,
    gm_visa_type_array,
    gm_internal_visa,
    gm_visa_issuance_date,
    gm_visa_expiration_date,
    gm_pa_fee_invoice_issued_date,
    gm_dep_fee_invoice_issued_date,
    gm_doc_fee_invoice_issued_date,
    gm_cancellation_fee_invoice_issued_date,
    escalation_onhold_on_other_team,
    rr_department,
    rr_what_kind_of_op_risk,
    rr_data_breach_has_occured,
    rr_kind_of_third_party_risk,
    rr_kind_of_tech_risk,
    rr_kind_of_data_risk,
    rr_kind_of_regulotaroy_risk,
    rr_kind_of_data_breach,
    rr_description_of_impact,
    rr_usd_amount_financial_impact,
    rr_number_of_users_affected,
    rr_impact_type,
    rr_risk_severity,
    rr_risk_probability,
    rr_actions_taken_to_remedy,
    rr_describe_actions_taken,
    rr_describe_planned_actions,
    rr_final_risk_event_score,
    rr_risk_manager_name,
    rr_risk_owner_name,
    rr_mass_terminations,
    rr_risk_type,
    rr_product_area,
    rr_team,
    rr_slack_channel,
    rr_due_date,
    onhold_on_other_team,
    was_ever_onhold_on_3rd_party,
    was_ever_on_3rd_party_enquiry_status,
    manual_redlines_ea_change_required,
    off_platform_redlining_level,
    l2_and_l3_main_or_sub_category,
    sop_team,
    sop_escalate_to,
    cxaa_request_type,
    cxaa_root_cause,
    cxaa_root_cause_comment,
    tpt_breached_at,
    pending_requestor_breached_at,
    l3_breached_at,
    pf_client,
    pf_client_admin_link,
    pf_client_tier,
    pf_client_arr,
    pf_churn_risk_score,
    pf_churn_risk_justification,
    pf_description,
    pf_desired_solution,
    pf_csm_piority_score,
    pf_csm_piority_justification,
    pf_product_vertical,
    pf_business_unit,
    pf_feature_location,
    pf_possible_disadvantages,
    pf_jira_zd_link,
    pf_growth_opp,
    pf_due_date,
    pf_timestamp,
    pf_reporter_team,
    pf_product_category,
    opsf_business_unit,
    opsf_churn_risk_score,
    opsf_type_of_issue,
    opsf_issue_manager,
    opsf_issue_owner,
    opsf_program,
    opsf_simplesat_id,
    opsf_nps_issue_type,
    opsf_nps_score,
    opsf_nps_status,
    opsf_nps_user_comment,
    psd_payroll_root_cause,
    psd_initial_ticket_quality,
    psd_quality_label_reason,
    is_this_for_eor_or_gp

from combine

-- Fivetran is looking into this deleted key. DR-2625 for more info
where issue_key != 'GRO-215'
