{{ config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
) }}

with user_group_array as (
    select
        u.id as user_id,
        array_agg(g.group_name) as user_groups
    from {{ source('jira','user') }} u
    left join {{ source('jira','user_group') }} g on u.id = g.user_id
    where g.group_name in ('Customer Support',
        'product',
        'Payroll Managers',
        'Sales',
        'Customer Success',
        'Expansion Operations',
        'FinCrime Operations',
        'Business Operation',
        'People Team',
        'Finance',
        'FinTech & Platform Ops',
        'Data & Analytics',
        'Growth Team',
        'CX App & Automation Ops',
        'Legal Operations',
        'Core Ops',
        'Global Mobility',
        'Employee Experience',
        'HR Experience',
        'Revenue Operations',
        'Technical Operations')
    group by 1
),

issues as (
    select
        ji.id as issue_id,
        ji.created as created_at,
        ji.due_date as due_date,
        ji.key as issue_key,
        ji.summary as issue_summary,
        ji.description as issue_description,
        re.name as resolution,
        ji.resolved as resolved_at,
        pr.key as project_key,
        case
            when lower(pr.name) in ('product-growth', 'growth-prod', 'growth (product)') then 'Growth'
            when lower(pr.name) in ('product-integrations') then 'Integrations'
            else pr.name
        end as project_name,
        case
            when pr.name in ('Home', 'Treasury')
            then 'Product'
            else proy.name
        end as project_category,
        u.name as assignee_name,
        u.email as assignee_email,
        u3.id as reporter_id,
        u3.name as reporter_name,
        u3.email as reporter_email,
        u2.name as lead_name,
        gr.group_name as user_group_dev,
        iff(gr3.group_name in ('Employee Experience', 'HR Experience'), true, false) as is_reporter_employee_experience,
        coalesce(prio.name, 'No priority') as priority,
        case
            when prio.name = 'Urgent' then '1) Urgent'
            when prio.name = 'High' then '2) High'
            when prio.name = 'Medium' then '3) Medium'
            when prio.name = 'Low' then '4) Low'
            when prio.name = 'No priority' then '5) No priority'
            else '5) No priority'
        end as priority_order,
        sc.name as status_category,
        case
            when lower(st.name) in ('to do')
                then 'To Do'
            when lower(st.name) in ('work in progress')
                then 'In Progress'
            else st.name
        end as status_name,
        case
            when lower(it.name) in ('sub-task', 'subtask') then 'Subtask'
            else it.name
        end as issue_type,
        case
            when datediff('day',created_at,current_date()) > 30 then ' 30 days +'
            else to_char(created_at,'yyyy-mm-dd')
        end as created_date_category,
        uga_rep.user_groups as reporter_groups

    from -- noqa: PRS
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','resolution') }} as re
            on re.id = ji.resolution
        left join {{ source('jira','project') }} as pr
            on pr.id = ji.project
        left join {{ source('jira','project_category') }} as proy
            on pr.project_category_id = proy.id
        left join {{ source('jira','priority') }} as prio
            on prio.id = ji.priority
        left join {{ source('jira','status') }} as st
            on st.id = ji.status
        left join {{ source('jira','status_category') }} as sc
            on sc.id = st.status_category_id
        left join {{ source('jira','issue_type') }} as it
            on it.id = ji.issue_type
        left join {{ source('jira','user') }} as u
            on u.id = ji.assignee
        left join {{ source('jira','user') }} as u2
            on u2.id = pr.lead_id
        left join {{ source('jira','user') }} as u3
            on u3.id = ji.reporter
        left join {{ source('jira','user_group') }} as gr
            on gr.user_id = u.id
            and lower(gr.group_name) = 'dev'
        left join {{ source('jira','user_group') }} as gr3
            on gr3.user_id = u3.id
            and gr3.group_name in ('Employee Experience', 'HR Experience')
        left join user_group_array as uga_rep
            on uga_rep.user_id = ji.reporter
    where ji._fivetran_deleted = false
),

bug_discovery as (
    select
        ifh.issue_id,
        fo.name
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10079')
        and ifh.is_active ilike '%true%'
),

ticket_legal_region as (
    select
        ifh.issue_id,
        fo.name as assigned_region_legal
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10316')
        and ifh.is_active ilike '%true%'
),

gtm_release_date as (
    select
        issue_id,
        value as release_date
    from
        {{ source('jira','issue_field_history') }}
    where
        field_id = 'customfield_10893'
        and is_active
),

gtm_release_status as (
    select
        ifh.issue_id,
        fo.name as release_status
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10012')
        and ifh.is_active
),

gtm_release_pm as (
    select
        issue_id,
        value as release_pm
    from
        {{ source('jira','issue_field_history') }}
    where
        field_id = 'customfield_10931'
        and is_active
),

gtm_product_ops as (
    select
        issue_id,
        value as product_ops
    from
        {{ source('jira','issue_field_history') }}
    where
        field_id = 'customfield_10932'
        and is_active
),

gtm_release_tier as (
    select
        ifh.issue_id,
        fo.name as release_tier
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10892')
        and ifh.is_active
),

gtm_release_product_area as (
    select
        imh.issue_id,
        array_agg(fo.name) as release_product_area
    from
        {{ source('jira','issue_multiselect_history') }} as imh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = imh.value
    where
        lower(imh.field_id) in ('customfield_10894')
        and imh.is_active
    group by 1
),

gtm_release_type as (
    select
        imh.issue_id,
        array_agg(fo.name) as release_type
    from
        {{ source('jira','issue_multiselect_history') }} as imh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = imh.value
    where
        lower(imh.field_id) in ('customfield_10895')
        and imh.is_active
    group by 1
),

gtm_release_item as (
    select
        ifh.issue_id,
        fo.name as gtm_item
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10891')
        and ifh.is_active
),

gtm_financial_implications as (
   select
        ifh.issue_id,
        fo.name as financial_implications
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_11181')
        and ifh.is_active
),

gtm_caused_by_issue_financial_implications as (
   select
        ji.id as issue_id,
        il.related_issue_id as caused_by_issue_id,
        fo.name as caused_by_issue_financial_implications
    from
        {{source('jira','issue_link') }} as il
        join {{ source('jira','issue') }} as ji
                on ji.id = il.issue_id
                and ji._fivetran_deleted = false
        join {{ source('jira','issue') }} as ji2
                on ji2.id = il.related_issue_id
                and ji._fivetran_deleted = false
        join {{ source('jira','issue_field_history') }} as ifh
                on ji2.id = ifh.issue_id
        join {{ source('jira','field_option') }} as fo
                on fo.id::text = ifh.value::text
    where
        lower(ifh.field_id) in ('customfield_11181')
        and ifh.is_active
        and fo.name is not null
),

gtm_stakeholders as (
    select
        imh.issue_id,
        array_agg(fo.name) as stakeholders
    from
        {{ source('jira','issue_multiselect_history') }} as imh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = imh.value
    where
        lower(imh.field_id) in ('customfield_10927')
        and imh.is_active
    group by 1
),

gtm_caused_by_issue as (
    select
        ji.id as issue_id,
        il.related_issue_id as caused_by_issue_id,
        ji2.key as caused_by_issue_key,
        st.name as caused_by_issue_status
    from
        {{source('jira','issue_link') }} as il
        left join {{ source('jira','issue') }} as ji
                on ji.id = il.issue_id
        left join {{ source('jira','issue') }} as ji2
                on ji2.id = il.related_issue_id
        left join {{ source('jira','status') }} as st
            on st.id = ji2.status
    where
        il.relationship = 'is caused by'
        and ji.project ='10253'
),

gtm_caused_by_child_issue as (
    select
        ji2.id as child_issue_id,
        count(ji2.id) as ct_child_issues,
        count(case when st.name in ('Closed', 'Ready to Deploy', 'Done') then ji2.id end) as ct_closed_child_issues
    from
        {{source('jira','issue') }} as ji
        left join {{ source('jira','issue') }} as ji2
                on ji.parent_id = ji2.id
        left join {{ source('jira','status') }} as st
            on st.id = ji.status
    group by 1
),

all_countries as (
    select
        ifh.issue_id,
        fo.name as all_countries
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10808')
        and ifh.is_active = true
),

is_customer_request as (
    select
        ifh.issue_id,
        fo.name as is_customer_request
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10732')
        and ifh.is_active = true
),

ea_redlines as (
    select
        ifh.issue_id,
        fo.name as ea_redlines
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_11154')
        and ifh.is_active = true
),

epic as (
    select
        ji.id as issue_id,
        ep.summary as epic_name,
        ep.key as epic_key,
        try_cast(ifh.value as integer ) as epic_value
    from -- noqa: PRS
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','epic') }} as ep
            on ep.key = ji.key
        left join {{ source('jira','issue_field_history') }} as ifh
            on ifh.issue_id = ji.id
            and lower(ifh.field_id) in ('customfield_10011', 'customfield_10014')
            and ifh.is_active ilike '%true%' and ifh.value is not null

),

epic1 as (
    select
        epic.issue_id,
        epic1.id as epic_issue_id,
        epic1.key as epic_key,
        epic1.summary as name,
        count(*) as count
    from {{ source('jira','epic') }} as epic1
        left join epic
            on epic.epic_value = epic1.id
    group by 1,2,3,4
),

epic_parent as (
    select
        ji.id as issue_id,
        ji.key,
        ji2.id as epic_issue_id,
        ji2.key as epic_key,
        coalesce(ji5.id, ji4.id, ji3.id, ji2.id) as top_epic_issue_id,
        coalesce(ji5.key, ji4.key, ji3.key, ji2.key) as top_epic_key,
        ji.summary as summary,
        ji2.summary as epic_parent_id_summary

    from -- noqa: PRS
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue') }} as ji2
            on ji2.id = ji.parent_id
                and ji.parent_id is not null
        left join {{ source('jira','issue') }} as ji3
            on ji3.id = ji2.parent_id
                and ji2.parent_id is not null
        left join {{ source('jira','issue') }} as ji4
            on ji4.id = ji3.parent_id
                and ji3.parent_id is not null
        left join {{ source('jira','issue') }} as ji5
            on ji5.id = ji4.parent_id
                and ji4.parent_id is not null
    where
        epic_issue_id is not null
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
    from epic_parent
    left join {{ source('jira','epic') }} as ep
        on ep.key = epic_parent.top_epic_key
),

commits_pr as (
    select
        ifh.issue_id,
        case
            when ifh.value is not null and ifh.value not ilike '{}'
            then 1
            else 0
        end as has_code_changes
    from {{ source('jira','issue_field_history') }} as ifh
    where
        ifh.field_id ilike '%customfield_10000%'
        and ifh.value is not null
        and ifh.value not ilike '{}'
        and ifh.is_active = 'True'
),

main_category__payments as (
    select
        issue_id,

        field_option_name as main_category__payments
    from {{ ref('int_jira_changelogs') }}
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
    from {{ ref('int_jira_changelogs') }} as jcl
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
        fo.name as oshd_tier
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_11048')
        and ifh.is_active
),

new_oshd_product_team_owning_issue as (
    select
        ifh.issue_id,
        fo.name as product_team_owning_oshd_issue
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_11049')
        and ifh.is_active
),

new_oshd_gap_cause as (
    select
        issue_id,
        value as oshd_cause
    from
        {{ source('jira','issue_field_history') }}
    where
        field_id = 'customfield_10672'
        and is_active
),

new_oshd_issue_sub_category as (
    select
        issue_id,
        value as oshd_issue_sub_category
    from
        {{ source('jira','issue_field_history') }}
    where
        field_id = 'customfield_11136'
        and is_active
),

new_oshd_notes as (
    select
        issue_id,
        value as oshd_notes
    from
        {{ source('jira','issue_field_history') }}
    where
        field_id = 'customfield_11053'
        and is_active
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
    from team_handling as th
    left join issues as i
        on th.issue_id = i.issue_id
    where i.project_key = 'OSHD'
),

payin_oshd_tier as (
    select
        th.issue_id,

        coalesce(
                -- TIER 3 definition:
                case when (
                        (issue_type in ('FinTech - Invoices', 'FinTech - Fraudulent Contractor Invoice Reversal', 'TechOps - Invoices', 'TechOps - Deposit Refunds', 'TechOps - Contracts')
                            AND (th.team__handling = 'Payments Engineering Team' OR th.team_handling = 'Payments Team'))
                        OR
                        (issue_type in ('TechOps - Payments')
                            AND main_category__payments in ('Client Invoices & Payment')
                            AND (th.team__handling = 'Payments Engineering Team' OR th.team_handling = 'Payments Team'))
                           )
                    then 'Tier 3' end,
                -- TIER 2 definition:
                case when (
                        (issue_type in ('FinTech - Invoices', 'FinTech - Fraudulent Contractor Invoice Reversal')
                            AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team')
                                OR th.team_handling in ('Fintech Ops' , 'Technical Operations')))
                            OR
                        (issue_type in ('TechOps - Contracts','TechOps - Invoices','TechOps - Deposit Refunds','TechOps - EOR','TechOps - Other')
                            AND (th.team__handling in ('Cards Operations Team', 'FinTech Operations Team', 'Payments Operations Team')
                                OR th.team_handling in ('Fintech Ops')))
                            OR
                        (issue_type = 'TechOps - Payments'
                            AND main_category__payments in ('Client Invoices & Payment')
                            AND (th.team_handling in ('Technical Operations', 'Fintech Ops')))
                            )
                    then 'Tier 2' end
                ) as payin_oshd_tier

    from team_handling as th
    left join issues as i
        on th.issue_id = i.issue_id
    left join main_category__payments as mcp
        on th.issue_id = mcp.issue_id
    where i.project_key = 'OSHD'
),

payout_oshd_tier as (
    select
        th.issue_id,

        coalesce(
                -- TIER 3 definition:
                case when (
                        (issue_type in ('FinTech - EOR Payments', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others')
                            AND (th.team__handling = 'Payments Engineering Team' OR th.team_handling = 'Payments Team'))
                        OR
                        (issue_type in ('TechOps - Payments')
                            AND main_category__payments in ('Contractor Withdrawals', 'EOR Payments')
                            AND (th.team__handling = 'Payments Engineering Team' OR th.team_handling = 'Payments Team'))
                           )
                    then 'Tier 3' end,
                -- TIER 2 definition:
                case when (
                        (issue_type in ('FinTech - EOR Payments', 'FinTech - Withdrawal', 'FinTech - Withdrawal - Others')
                            AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team')
                                OR th.team_handling in ('Fintech Ops' , 'Technical Operations')))
                            OR
                        (issue_type = 'TechOps - Payments'
                            AND main_category__payments in ('Contractor Withdrawals', 'EOR Payments')
                            AND (th.team_handling in ('Technical Operations', 'Fintech Ops')))
                            )
                    then 'Tier 2' end
                ) as payout_oshd_tier

    from team_handling as th
    left join issues as i
        on th.issue_id = i.issue_id
    left join main_category__payments as mcp
        on th.issue_id = mcp.issue_id
    where i.project_key = 'OSHD'
),

deel_card_oshd_tier as (
    select
        th.issue_id,

        coalesce(
                -- TIER 3 definition:
                case when (
                        (issue_type in ('FinTech - Deel Card')
                            AND (th.team__handling = 'Payments Engineering Team' OR th.team_handling = 'Payments Team'))
                        OR
                        (issue_type in ('TechOps - Payments')
                            AND main_category__payments in ('Deel Card')
                            AND (th.team__handling = 'Payments Engineering Team' OR th.team_handling = 'Payments Team'))
                           )
                    then 'Tier 3' end,
                -- TIER 2 definition:
               case when (
                        (issue_type in ('FinTech - Deel Card')
                            AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team', 'Cards Operations Team')
                                OR th.team_handling in ('Fintech Ops' , 'Technical Operations')))
                            OR
                        (issue_type = 'TechOps - Payments'
                            AND main_category__payments in ('Deel Card')
                            AND (th.team__handling in ('Cards Operations Team', 'Fintech Customer Operations Team', 'FinTech Operations Team', 'Technical Operations Team') or th.team_handling in ('Technical Operations', 'Fintech Ops')))
                            )
                    then 'Tier 2' end
                ) as deel_card_oshd_tier

    from team_handling as th
    left join issues as i
        on th.issue_id = i.issue_id
    left join main_category__payments as mcp
        on th.issue_id = mcp.issue_id
    where i.project_key = 'OSHD'
),

deel_advance_oshd_tier as (
    select
        th.issue_id,

        coalesce(
                -- TIER 3 definition:
                case when (
                        (issue_type in ('FinTech - Deel Advance')
                            AND (th.team__handling = 'Payments Engineering Team' OR th.team_handling = 'Payments Team'))
                        OR
                        (issue_type in ('TechOps - Payments')
                            AND main_category__payments in ('Deel Advance')
                            AND (th.team__handling = 'Payments Engineering Team' OR th.team_handling = 'Payments Team'))
                           )
                    then 'Tier 3' end,
                -- TIER 2 definition:
               case when (
                        (issue_type in ('FinTech - Deel Advance')
                            AND (th.team__handling in ('FinTech Operations Team', 'Technical Operations Team', 'Fintech Customer Operations Team', 'Payments Operations Team')
                                OR th.team_handling in ('Fintech Ops' , 'Technical Operations')))
                            OR
                        (issue_type = 'TechOps - Payments'
                            AND main_category__payments in ('Deel Advance')
                            AND (th.team__handling in ('Technical Operations') or th.team_handling in ('Fintech Ops')))
                            )
                    then 'Tier 2' end
                ) as deel_advance_oshd_tier

    from team_handling as th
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
    from team_handling as th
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
    from team_handling as th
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
    from team_handling as th
    left join issues as i
        on th.issue_id = i.issue_id
    left join (select
        ifh.issue_id,
        ifh.value
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ( 'customfield_10010')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null) ort2
        on th.issue_id = ort2.issue_id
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
    from team_handling as th
    left join issues as i
        on th.issue_id = i.issue_id
    left join (select
        ifh.issue_id,
        ifh.value
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ( 'customfield_10010')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null) ort2
        on th.issue_id = ort2.issue_id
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
    from team_handling as th
    left join issues as i
        on th.issue_id = i.issue_id
    left join (select
        ifh.issue_id,
        ifh.value
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ( 'customfield_10010')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null) ort2
        on th.issue_id = ort2.issue_id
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
    from team_handling as th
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
    from team_handling as th
    left join issues as i
        on th.issue_id = i.issue_id
    where i.project_key = 'OSHD'
),

assignees as (
    select
        jcl.issue_id,
        count(distinct jcl.field_value_updated) as number_of_assignees
    from {{ ref('int_jira_changelogs') }} jcl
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
    from {{ ref('int_jira_changelogs') }} as jcl
    where
        jcl.field_name = 'Status'
        and jcl.status_update = 'Escalated' --and jcl.update_is_active = 'TRUE'
    group by 1,2
),

last_field_update as (
    select
        jcl.issue_id,
        max(jcl.field_updated_at) as last_field_update_date
    from {{ ref('int_jira_changelogs') }} as jcl
    group by 1
),

last_status_update as (
    select distinct
        jcl.issue_id,
        first_value(jcl.field_updated_at) over(partition by jcl.issue_id order by jcl.field_updated_at desc) as last_status_update_date,
        first_value(jcl.user_name) over(partition by jcl.issue_id order by jcl.field_updated_at desc) as last_status_updated_by_user
    from {{ ref('int_jira_changelogs') }} as jcl
    where jcl.field_name = 'Status'
),

last_comment as (
    select
        co.issue_id,
        max(co.updated) as last_comment_date
    from {{ source('jira','comment') }} as co
    group by 1
),

story_points as (
    select
        ji.id as issue_id,
        round(coalesce(ifh.value,1),2) as story_points
    from -- noqa: PRS
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
    where
        lower(ifh.field_id) in ('customfield_10026')
        and ifh.is_active ilike '%true%'
),

reopened_status as (
    select
        ji.issue_id,
        max(jcl.field_updated_at) as last_reopening,
        count(*) as times_reopened
    from issues as ji
        left join {{ ref('int_jira_changelogs') }} as jcl
            on jcl.issue_id = ji.issue_id
    where
        jcl.field_name = 'Status'
        and jcl.status_update ilike 'reopened'
    group by 1
),

category_of_the_issue as (
    select
        ji.id as issue_id,
        fo.name as issue_category
    from -- noqa: PRS
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
        left join {{ source('jira','field_option') }} as fo
            on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10080')
        and ifh.is_active ilike '%true%'
),

oshd_team_handling as (
    select
        ifh.issue_id,
        fo.name as oshd_team_handling
    from
        {{ source('jira','issue_field_history') }} as ifh
    join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10485')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

time_to_assign as (
    select
        issue_id,
        min(time) as first_assigned_at
    from {{ source('jira','issue_field_history') }}
    where
        field_id = 'assignee'
        and value is not null
    group by 1
),

client_name_request as (
    select
        ifh.issue_id,
        ifh.value
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10172')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

ticket_start_date as (
    select distinct
        ifh.issue_id,
        ifh.value as ticket_start_date
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10015')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

impact_field as (
    select distinct
        ifh.issue_id,
        ifh.value as impact_field
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10393')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

target_kpi as (
    select distinct
        ifh.issue_id,
        ifh.value as target_kpi
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10391')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

ticket_size as (
    select distinct
        ifh.issue_id,
        fo.name as ticket_size
    from
        {{ source('jira','issue_field_history') }} as ifh
    join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10390')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

legal_request_summary as (
    select
        ji.issue_id,
        left(ji.issue_summary,(charindex(' - ', issue_summary)) - 1) as legal_summary_type
    from
        issues as ji
    where ji.project_key in ('LSD', 'DL')
),

legal_request_type as (
    select
        ifh.issue_id,
        fo.name
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10203', 'customfield_10412')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

incorrectly_requested as (
    select
        ifh.issue_id,
        fo.name
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10413')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

corresponding_type_of_this_request as (
    select
        ifh.issue_id,
        fo.name
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10411')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

decline_reason as (
    select
        ifh.issue_id,
        fo.name,
        row_number() over(partition by ifh.issue_id order by ifh.time) as row_no --this line removes decline_reson duplicates from incorrectly raised OSHD tickets - each ticket should have only 1 subcategory
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10403', 'customfield_10405')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
    qualify row_number() over(partition by ifh.issue_id order by ifh.time) = 1
),

oshd_subcategory as (
    select
        ifh.issue_id,
        fo.name,
        row_number() over(partition by ifh.issue_id order by ifh.time) as row_no --this line removes subcategory duplicates from incorrectly raised OSHD tickets - each ticket should have only 1 subcategory
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ( 'customfield_10445', 'customfield_10446', 'customfield_10458', 'customfield_10439',
                                'customfield_10460', 'customfield_10461', 'customfield_10440', 'customfield_10443',
                                'customfield_10462', 'customfield_10466', 'customfield_10463', 'customfield_10441',
                                'customfield_10449', 'customfield_10438', 'customfield_10444', 'customfield_10442',
                                'customfield_10453', 'customfield_10454', 'customfield_10665', 'customfield_10705'
)
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
    qualify row_number() over(partition by ifh.issue_id order by ifh.time) = 1
),

oshd_subcategory_2 as (
    select
        ifh.issue_id,
        fo.name,
        row_number() over(partition by ifh.issue_id order by ifh.time) as row_no --this line removes subcategory duplicates from incorrectly raised OSHD tickets - each ticket should have only 1 subcategory
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10749', 'customfield_10706', 'customfield_10748', 'customfield_10747',
                                'customfield_10708', 'customfield_10714', 'customfield_10709', 'customfield_10712',
                                'customfield_10717', 'customfield_10707', 'customfield_10711', 'customfield_10716',
                                'customfield_10713', 'customfield_10715', 'customfield_10828'
)
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
    qualify row_number() over(partition by ifh.issue_id order by ifh.time) = 1
),

oshd_gap_type as (
    select
        ifh.issue_id,
        fo.name
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10411')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
        and fo.name not in ('Common', 'Gap', 'Complex', 'Incorrectly Requested') --Exclude previous categories that were replaced
),

oshd_is_bug as (
    select
        ifh.issue_id,
        true as is_bug
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
        on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10437')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
        and fo.name = 'Bug'
),

contractor_email1 as (
    select distinct
        ifh.issue_id,
        trim(lower(ifh.value)) as contractor_email1
    from
        {{ source('jira', 'issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10136')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
        and ifh.value ilike '%@%'
        and trim(ifh.value) not like '% %'
),

contractor_email2 as (
    select distinct
        ifh.issue_id,
        trim(lower(ifh.value)) as contractor_email2
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10197')
        and ifh.is_active ilike '%true%'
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
        left join {{ source('jira','comment') }} as co
            on co.issue_id = ji.issue_id
        where
            ji.sla_starting_timer < co.created
        group by 1,2
),

team_owner as (
        select
            ifh.issue_id,
            fo.name as team_owning_the_request
        from {{ source('jira','issue_field_history') }} as ifh
            left join {{ source('jira','field_option') }} as fo
                on fo.id = ifh.value
        where
            lower(ifh.field_id) in ('customfield_10416')
            and ifh.is_active ilike '%true%'
            and ifh.value is not null
),

employment_country as (
    select
        ifh.issue_id,
        fo.name as employment_country,
        row_number() over(partition by ifh.issue_id order by ifh.time) as row_no
    from {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10494', 'customfield_10808')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
    qualify row_number() over(partition by ifh.issue_id order by ifh.time) = 1
),

deel_user_profile_id as (
    select
        ifh.issue_id,
        ifh.value as admin_link_to_the_profile,
        split_part(split_part(ifh.value, 'users/',2),'/',1) as vitally_id
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10645')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

oshd_request_type2 as (
    select
        ifh.issue_id,
        ifh.value
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ( 'customfield_10010')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

withdrawal_provider as (
    select
        ifh.issue_id,
        fo.name as withdrawal_provider
    from {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10459')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

withdrawal_currency as (
    select
        ifh.issue_id,
        substring(fo.name,-3,3) as withdrawal_currency
    from {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10685')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

eor_main_category as (
    select
        ifh.issue_id,
        fo.name as eor_main_category
    from {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_10627')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

what_is_lacking as (
    select
        ifh.issue_id,
        fo.name as what_is_lacking_escalation_reason,
        u.name as what_is_lacking_author_name
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
        left join {{ source('jira','user') }} as u
            on ifh.author_id = u.id
    where
        lower(ifh.field_id) in ('customfield_10702')
        and ifh.is_active ilike '%true%'
        and fo.name is not null
),

what_type_of_access_is_required as (
    select
        ifh.issue_id,
        fo.name as what_type_of_access_is_required,
        u.name as what_type_of_access_is_required_author_name
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
        left join {{ source('jira','user') }} as u
            on ifh.author_id = u.id
    where
        lower(ifh.field_id) in ('customfield_10736') and
         ifh.is_active ilike '%true%' and
         fo.name is not null
),

reasons_for_handover as (
    select
        ifh.issue_id,
        fo.name as reasons_for_handover,
        u.name as reasons_for_handover_author_name
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
        left join {{ source('jira','user') }} as u
            on ifh.author_id = u.id
    where
        lower(ifh.field_id) in ('customfield_10910')
        and ifh.is_active ilike '%true%'
        and fo.name is not null
),

contractor_name as (
    select
        ifh.issue_id,
        ifh.value as contractor_name
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10213')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

amount_to_be_refunded as (
    select
        ifh.issue_id,
        ifh.value as amount_to_be_refunded
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10745')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

organization_id as (
    select
        ifh.issue_id,
        ifh.value as organization_id
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_11249')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

contract_oid as (
    select
        ifh.issue_id,
        ifh.value as contract_oid
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10384')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

admin_contract_link as (
    select
        ifh.issue_id,
        ifh.value as admin_contract_link
    from
        {{ source('jira','issue_field_history') }} as ifh
    where
        lower(ifh.field_id) in ('customfield_10678')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

customer_tier as (
    select
        ifh.issue_id,
        fo.name as customer_tier
    from
        {{ source('jira','issue_field_history') }} as ifh
    left join {{ source('jira','field_option') }} as fo
            on fo.id = ifh.value
    where
        lower(ifh.field_id) in ('customfield_11253')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

labels_array as (
    select
        multi2.issue_id,
        array_agg(multi2.value) as labels_array
    from {{ source('jira','issue_multiselect_history') }} as multi2
    where multi2.is_active ilike '%true%'
    and multi2.field_id = 'labels'
    group by 1
),

product_line_assignment as (
    select
        ifh.issue_id,
        fo.name
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) = 'customfield_10410'
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

payroll_month as (
    select
        ifh.issue_id,
        fo.name as payroll_month
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10310')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

payroll_year as (
    select
        ifh.issue_id,
        fo.name as payroll_year
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10903')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

false_alarm as (
    select
        ifh.issue_id,
        fo.name as was_this_false_alarm
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10835')
        and ifh.is_active ilike '%true%'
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
    from {{ source('jira','issue_field_history') }} as ifh
        left join {{ ref('zd_users') }} as u
            on u.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10879')
        and ifh.is_active ilike '%true%'
        and ifh.value is not null
),

payroll_product_area as (
    select
        ifh.issue_id,
        fo.name as payroll_product_area
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10938')
        and ifh.is_active
),

gp_category as (
    select
        ifh.issue_id,
        fo.name as main_category_global_payroll
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_10777')
        and ifh.is_active
        and ifh.value is not null
),

gp_require_deployement as (
    select
        ifh.issue_id,
        fo.name as does_the_fix_require_deployment
    from
        {{ source('jira','issue_field_history') }} as ifh
        left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_11226')
        and ifh.is_active
        and ifh.value is not null
),

issue_domain as (
    select
        ifh.issue_id,
        fo.name as issue_domain
    from
         {{ source('jira','issue_field_history') }} as ifh
    left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_11252')
        and ifh.is_active
        and ifh.value is not null
),

components_health_design_system as (
    select
        ifh.issue_id,
        fo.name as components_health
    from
         {{ source('jira','issue_field_history') }} as ifh
    left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_12384')
        and ifh.is_active
        and ifh.value is not null
),

sla_target_end as (
    select
        ji.id as issue_id,
        ifh.value as sla_target_end
    from -- noqa: PRS
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
    where
        lower(ifh.field_id) in ('customfield_10023')
        and ifh.is_active ilike '%true%'
),

gm_country as (
    select
        ifh.issue_id,
        fo.name as gm_country
    from
         {{ source('jira','issue_field_history') }} as ifh
    left join {{ source('jira','field_option') }} as fo
            on fo.id::string = ifh.value::string
    where
        lower(ifh.field_id) in ('customfield_11145')
        and ifh.is_active
        and ifh.value is not null
),

gm_visa_type as (
    select
        multi2.issue_id,
        array_agg(multi2.value) as gm_visa_type_array
    from {{ source('jira','issue_multiselect_history') }} as multi2
    where multi2.is_active ilike '%true%'
    and multi2.field_id = 'customfield_11104'
    group by 1
),

gm_visa_issuance_date as (
    select
        ji.id as issue_id,
        ifh.value as gm_visa_issuance_date
    from
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
    where
        lower(ifh.field_id) in ('customfield_11108')
        and ifh.is_active ilike '%true%'
),

gm_visa_expiration_date as (
    select
        ji.id as issue_id,
        ifh.value as gm_visa_expiration_date
    from
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
    where
        lower(ifh.field_id) in ('customfield_11109')
        and ifh.is_active ilike '%true%'
),

gm_pa_fee_invoice_issued_date as (
    select
        ji.id as issue_id,
        ifh.value as gm_pa_fee_invoice_issued_date
    from
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
    where
        lower(ifh.field_id) in ('customfield_11192')
        and ifh.is_active ilike '%true%'
),

gm_dep_fee_invoice_issued_date as (
    select
        ji.id as issue_id,
        ifh.value as gm_dep_fee_invoice_issued_date
    from
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
    where
        lower(ifh.field_id) in ('customfield_11193')
        and ifh.is_active ilike '%true%'
),

gm_gov_fee_invoice_issued_date as (
    select
        ji.id as issue_id,
        ifh.value as gm_gov_fee_invoice_issued_date
    from
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
    where
        lower(ifh.field_id) in ('customfield_11194')
        and ifh.is_active ilike '%true%'
),

gm_doc_fee_invoice_issued_date as (
    select
        ji.id as issue_id,
        ifh.value as gm_doc_fee_invoice_issued_date
    from
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
    where
        lower(ifh.field_id) in ('customfield_11195')
        and ifh.is_active ilike '%true%'
),

gm_cancellation_fee_invoice_issued_date as (
    select
        ji.id as issue_id,
        ifh.value as gm_cancellation_fee_invoice_issued_date
    from
        {{ source('jira','issue') }} as ji
        left join {{ source('jira','issue_field_history') }} as ifh
            on ji.id = ifh.issue_id
    where
        lower(ifh.field_id) in ('customfield_11196')
        and ifh.is_active ilike '%true%'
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
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, ort2.value) ilike any('%EX%', '%HRX%'))
                then 'Employee Experience Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, ort2.value) ilike '%Fintech%' and coalesce(ilsp.issue_type, ort2.value) not ilike '%FinTech - FinCrime%')
                then 'Fintech Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, ort2.value) ilike '%FinTech - FinCrime%'
                then 'FinCrime Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and (coalesce(ilsp.issue_type, ort2.value) ilike '%Core Operations%' or ilsp.issue_type in ('TechOps - Deposit Refunds'))
                then 'Core Operations Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, ort2.value) ilike '%Expansion Operations%'
                then 'Expansion Operations Service Desk'
            when ilsp.project_key in ('OSHD', 'COHD') and coalesce(ilsp.issue_type, ort2.value) ilike '%Legal%'
                then 'Legal Service Desk'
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
        poot.payout_oshd_tier,
        dcot.deel_card_oshd_tier,
        daot.deel_advance_oshd_tier,
        oot.onboarding_oshd_tier,
        plot.platform_oshd_tier,
        ccot.contracts_core_oshd_tier,
        eot.extra_oshd_tier,
        sot.shield_oshd_tier,
        iot.integrations_oshd_tier,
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
        case
            when wp.withdrawal_provider ilike '%jpm%' then 'jpmorgan'
            when wp.withdrawal_provider = 'Bank Transfer (SWIFT / Local Bank)' then 'bts'
            else lower(wp.withdrawal_provider)
        end as withdrawal_provider,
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
        cbi.caused_by_issue_id,
        cbi.caused_by_issue_key,
        cbi.caused_by_issue_status,
        cbci.ct_child_issues,
        cbci.ct_closed_child_issues,
        alc.all_countries,
        isr.is_customer_request,
        ppa.payroll_product_area,
        gpc.main_category_global_payroll,
        gprd.does_the_fix_require_deployment,
        ear.ea_redlines,
        case
            when ear.ea_redlines = 'Yes' then 'off_platform'
            when ilsp.issue_type = 'Legal - EA/Redline' then 'off_platform'
            when laba.labels_array::text ilike '%redlining%' then 'on_platform'
        end as redlining_type,
        acl.admin_contract_link,
        substring(regexp_substr(acl.admin_contract_link, 'https://admin.deel.network/contracts\\W+\\w+'), len('https://admin.deel.network/contracts/')+1) as contract_oid,
        case
            --when oid.organization_id is not null then oid.organization_id
            when ilsp.issue_description not ilike '%admin.deel.training%' and labels_array::text ilike  '%Redlining%'
                then substring(regexp_substr(ilsp.issue_description, 'https://admin.deel.network/organizations\\W+\\w+'), len('https://admin.deel.network/organizations/')+1)
        end as ea_redlining_organization_id,
        case
            --when coid.contract_oid is not null then coid.contract_oid
            when ilsp.issue_description not ilike '%admin.deel.training%' and labels_array::text ilike  '%Redlining%'
                then substring(regexp_substr(ilsp.issue_description, 'https://admin.deel.network/contracts\\W+\\w+'), len('https://admin.deel.network/contracts/')+1)
        end as ea_redlining_contract_oid,
        ido.issue_domain,
        iff(laba.labels_array::text ilike '%escalated-l3%', true, false) as is_l3_escalated,
        cti.customer_tier,
        ch.components_health,
        ste.sla_target_end,
        gmc.gm_country,
        gmvt.gm_visa_type_array,
        gmvid.gm_visa_issuance_date,
        gmved.gm_visa_expiration_date,
        gmpiid.gm_pa_fee_invoice_issued_date,
        gmdiid.gm_dep_fee_invoice_issued_date,
        gmdociid.gm_doc_fee_invoice_issued_date,
        gmciid.gm_cancellation_fee_invoice_issued_date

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
        left join gp_category as gpc
            on ilsp.issue_id = gpc.issue_id
        left join gp_require_deployement as gprd
            on ilsp.issue_id = gprd.issue_id
        left join ea_redlines ear
            on ilsp.issue_id = ear.issue_id
        left join issue_domain as ido
            on ilsp.issue_id = ido.issue_id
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
        left join sla_target_end as ste
            on ste.issue_id = ilsp.issue_id
        left join gm_country as gmc
            on gmc.issue_id = ilsp.issue_id
        left join gm_visa_type as gmvt
            on gmvt.issue_id = ilsp.issue_id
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
        order by 1
)

select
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
    story_points,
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
    payout_oshd_tier,
    deel_card_oshd_tier,
    deel_advance_oshd_tier,
    onboarding_oshd_tier,
    platform_oshd_tier,
    contracts_core_oshd_tier,
    extra_oshd_tier,
    shield_oshd_tier,
    integrations_oshd_tier,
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
    caused_by_issue_id,
    caused_by_issue_status,
    caused_by_issue_key,
    ct_child_issues,
    ct_closed_child_issues,
    all_countries,
    is_customer_request,
    payroll_product_area,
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
    sla_target_end,
    gm_country,
    gm_visa_type_array,
    gm_visa_issuance_date,
    gm_visa_expiration_date,
    gm_pa_fee_invoice_issued_date,
    gm_dep_fee_invoice_issued_date,
    gm_doc_fee_invoice_issued_date,
    gm_cancellation_fee_invoice_issued_date

from combine

-- Fivetran is looking into this deleted key. DR-2625 for more info
where issue_key != 'GRO-215'
