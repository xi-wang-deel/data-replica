{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with zd_solved_at as (
    select
        t.ticket_id,
        max(case when t.field_name = 'status' and t.value = 'solved' then t.updated end) as solved_at
    from
        {{ ref('zd_tickets_field_history') }} as t
    group by 1
)

select
   fl._row as id_row,
   fl.requester,
   fl.time::timestamp as created_time,
   case
       when fl.department = 'N/A - from Zendesk' then 'Support'
       when fl.department = 'N/A - from JIRA' then 'L2 Ops'
       else fl.department
   end as requester_department,
   fl.reason_for_fast_lane,
   case
       when fl.reason_for_fast_lane = 'Company Trust' then 'Company Trust'
       else 'Fast Lane'
   end as support_category,
   fl.zendesk_link,
   coalesce(nullif(split_part(fl.zendesk_link, '/tickets/', 2),''),nullif(split_part(fl.zendesk_link, '/requests/', 2),'')) as zendesk_ticket_link,
   fl.jira_link,
   split_part(fl.jira_link, '/browse/', 2) as jira_issue_link,
   fl.jira_assignee,
   fl.customer_s_email as customer_email,
   fl.contract_link as admin_contract_link,
   fl.issue_description,
   fl.approver,
   nullif(fl.approval_time, 'NA')::timestamp as approval_time,
   zdu.name as zd_ticket_assignee,
   t.status as zd_status,
   t.custom_root_cause_support as zd_root_cause,
   t.custom_country as zd_country,
   t.sf_tier as zd_customer_tier,
   t.tags as zd_admin_tags,
   t.priority as zd_priority,
   zt.solved_at as zd_solved_at,
   gr.name as zd_group_name,
   ji.status_category as ji_status_category,
   ji.resolved_at as ji_resolved_at,
   ji.oshd_subcategory,
   ji.request_type_v2,

   ---COMPANY TRUST Cols ----
   fl.company_trust_source,
   fl.company_trust_main_issue_driver

from {{ source('zendesk_support', 'help_support_fast_lane') }} as fl
left join {{ ref('zd_tickets') }} as t
    on zendesk_ticket_link::string = t.id::string
left join {{ ref('fact_jira_issues') }} as ji
    on ji.issue_key = jira_issue_link
left join zd_solved_at as zt
    on zendesk_ticket_link::string = zt.ticket_id::string
left join {{ ref('zd_users') }} as zdu
    on t.assignee_id = zdu.id
left join {{ ref('zd_groups') }} as gr
    on t.group_id = gr.id
