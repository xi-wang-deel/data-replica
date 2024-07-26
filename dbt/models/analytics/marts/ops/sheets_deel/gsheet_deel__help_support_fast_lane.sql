-- gsheet_deel__help_support_fast_lane.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with zd_solved_at as (
    select
        t.ticket_id,
        max(case when t.field_name = 'status' and t.field_value_raw = 'solved' then t.field_updated_at end) as solved_at
    from
        {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }} as t
    group by 1
)

select

    -- IDs
    fl.id_row,

    -- Strings
    fl.requester,
    fl.requester_department,
    fl.reason_for_fast_lane,
    fl.support_category,
    fl.zendesk_link,
    fl.zendesk_ticket_link,
    fl.jira_link,
    fl.jira_issue_link,
    fl.jira_assignee,
    fl.customer_email,
    fl.admin_contract_link,
    fl.issue_description,
    fl.approver,
    fl.company_trust_source,
    fl.company_trust_main_issue_driver,
    fl.reviews_team_approval_status,
    fl.rca,
    zdu.name as zd_ticket_assignee,
    t.status as zd_status,
    t.custom_root_cause_support as zd_root_cause,
    t.requester_country as zd_country,
    t.sf_tier as zd_customer_tier,
    t.all_tags_aggregated as zd_admin_tags,
    t.priority as zd_priority,
    iff(rci.root_cause_domain_mapping = 'Payroll Calulations', 'Payroll Calculations', rci.root_cause_domain_mapping) as zd_domain,
    rci.domain_product_team_mapping as zd_domain_product_team_mapping,
    gr.name as zd_group_name,
    ji.status_category as ji_status_category,
    ji.oshd_subcategory,
    ji.oshd_request_type2,

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    fl.created_time,
    fl.approval_time,
    zt.solved_at as zd_solved_at,
    ji.resolved_at as ji_resolved_at

    -- Semi-structured data


from
    {{ ref('stg_zendesk_support_deel__help_support_fast_lane') }} as fl
    left join {{ ref('int_zendesk_support_deel__tickets') }} as t
        on fl.zendesk_ticket_link::string = t.ticket_id::string
    left join {{ ref('int_zendesk_support_deel__root_cause_mapping') }} as rci
        on t.ticket_id = rci.ticket_id
    left join {{ ref('fact_jira_issues') }} as ji
        on fl.jira_issue_link = ji.issue_key
    left join zd_solved_at as zt
        on fl.zendesk_ticket_link::string = zt.ticket_id::string
    left join {{ ref('int_zendesk_support_deel__users') }} as zdu
        on t.assignee_id = zdu.user_id
    left join {{ ref('stg_zendesk_support_deel__groups') }} as gr
        on t.group_id = gr.group_id
