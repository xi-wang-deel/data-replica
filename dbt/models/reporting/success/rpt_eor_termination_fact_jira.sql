-- rpt_eor_termination_fact_jira.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}


-- Description:
-- This report is ingested into looker as an explore
-- This report is used to provide data on eor terminations
-- and jira tickets associated with the termination per org

with eor_termination as ( -- get eor termination data on contract level
    select distinct
        eor_contract_id,
        request_step__reason,
        request_step__additional_reason,
        request_step__reason_detail,
        desired_end_date as desired_end_at,
        end_date as end_at
    from {{ ref('eor_termination_flows') }}
    where eor_contract_id is not null
),

eor_contracts as ( -- get eor contract level data
    select
        eor_contract_id,
        contract_id,
        actual_start_date as actual_start_at,
        employment_country,
        salary,
        management_fee_usd,
        eor_management_commission
    from {{ ref('fact_eor_contracts') }}
    where eor_contract_id is not null
),

fact_contracts as ( -- get additional contract level data
    select
        organization_id,
        contract_id,
        name as employee_name
    from {{ ref('fact_contracts') }}
    where organization_id is not null
),

dim_org as ( -- get org level data
    select
        organization_id,
        name as company_name,
        legal_entity_country_code as company_country,
        latest_revenue_saas_change as latest_saas_change
    from {{ ref('dim_organization') }}
    where organization_id is not null
),


-- get the no. jira tickets associated with an org for each issue_type
jira_tickets as (
    select
        opsf_org_id as organization_id,
        count(
            case when issue_type = 'Benefits Operations Log' then issue_type end
        ) as benefits_operations_log,
        count(
            case when issue_type = 'Client Escalation' then issue_type end
        ) as client_escalation,
        count(
            case when issue_type = 'General Operations Log' then issue_type end
        ) as general_operations_log,
        count(
            case when issue_type = 'GP Operations Log' then issue_type end
        ) as gp_operations_log,
        count(
            case when issue_type = 'HRX Operations Log' then issue_type end
        ) as hrx_operations_log,
        count(
            case when issue_type = 'Operational Excellence' then issue_type end
        ) as operational_excellence,
        count(
            case when issue_type = 'Sales Ops Feedback' then issue_type end
        ) as sales_ops_feedback,
        count(
            case
                when issue_type = 'Scale Client Escalations' then issue_type
            end
        ) as scale_client_escalations,
        count(
            case when issue_type = 'Success Ops Feedback' then issue_type end
        ) as success_ops_feedback
    from {{ ref('fact_jira_issues') }}
    where
        organization_id is not null
        and project_key = 'POST'
    group by organization_id
),

vitally_accounts as ( -- get vitally data
    select distinct
        organization_id,
        latest_saas_change
    from {{ ref('vitally_accounts') }}
),

final as (
    select
        eorct.contract_id,
        facts.organization_id,
        facts.employee_name,
        eorct.employment_country,
        dimorg.company_name,
        dimorg.company_country,
        eorct.actual_start_at,
        eortm.desired_end_at,
        eortm.end_at,
        eorct.salary,
        eorct.management_fee_usd,
        eorct.eor_management_commission,
        eortm.request_step__reason,
        eortm.request_step__additional_reason,
        eortm.request_step__reason_detail,
        jiras.benefits_operations_log,
        jiras.client_escalation,
        jiras.general_operations_log,
        jiras.gp_operations_log,
        jiras.hrx_operations_log,
        jiras.operational_excellence,
        jiras.sales_ops_feedback,
        jiras.scale_client_escalations,
        jiras.success_ops_feedback,
        dimorg.latest_saas_change

    from eor_termination as eortm
        left join eor_contracts as eorct
            on eortm.eor_contract_id = eorct.eor_contract_id
        left join fact_contracts as facts
            on eorct.contract_id = facts.contract_id
        left join dim_org as dimorg
            on facts.organization_id = dimorg.organization_id
        left join jira_tickets as jiras
            on facts.organization_id::text = jiras.organization_id
        left join vitally_accounts as vitally
            on facts.organization_id = vitally.organization_id
)

select *
from final
