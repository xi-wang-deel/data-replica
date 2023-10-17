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
-- This report is used to provide data on eor terminations and jira tickets associated with the termination per org

with eor_termination as ( -- get eor termination data on contract level
    select distinct
        eor_contract_id,
        request_step__reason,
        request_step__additional_reason,
        request_step__reason_detail,
        desired_end_date,
        end_date
    from {{ ref('eor_termination_flows') }}
    where eor_contract_id is not null
),

eor_contracts as ( -- get eor contract level data
    select
        eor_contract_id,
        contract_id,
        actual_start_date,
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
        name as employee_name,
    from {{ ref('fact_contracts') }}
    where organization_id is not null
),

dim_org as ( -- get org level data
    select
        organization_id,
        name as company_name,
        legal_entity_country_code as company_country,
    from {{ ref('dim_organization') }}
    where organization_id is not null
),


jira_tickets as ( -- get the no. jira tickets associated with an org for each issue_type
    select
        opsf_org_id as organization_id,
        count(case when issue_type = 'Benefits Operations Log' then issue_type end) as benefits_operations_log,
        count(case when issue_type = 'Client Escalation' then issue_type end) as client_escalation,
        count(case when issue_type = 'General Operations Log' then issue_type end) as general_operations_log,
        count(case when issue_type = 'GP Operations Log' then issue_type end) as gp_operations_log,
        count(case when issue_type = 'HRX Operations Log' then issue_type end) as hrx_operations_log,
        count(case when issue_type = 'Operational Excellence' then issue_type end) as operational_excellence,
        count(case when issue_type = 'Sales Ops Feedback' then issue_type end) as sales_ops_feedback,
        count(case when issue_type = 'Scale Client Escalations' then issue_type end) as scale_client_escalations,
        count(case when issue_type = 'Success Ops Feedback' then issue_type end) as success_ops_feedback
    from {{ ref('fact_jira_issues') }}
    where organization_id is not null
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
        eorc.contract_id,
        fact.organization_id,
        fact.employee_name,
        eorc.employment_country,
        org.company_name,
        org.company_country,
        eort.actual_start_date,
        eort.desired_end_date,
        eort.end_date,
        eorc.salary,
        eorc.management_fee_usd,
        eorc.eor_management_commission,
        eort.request_step__reason,
        eort.request_step__additional_reason,
        eort.request_step__reason_detail,
        jira.benefits_operations_log,
        jira.client_escalation,
        jira.general_operations_log,
        jira.gp_operations_log,
        jira.hrx_operations_log,
        jira.operational_excellence,
        jira.sales_ops_feedback,
        jira.scale_client_escalations,
        jira.success_ops_feedback,
        vit.latest_saas_change

    from eor_termination as eort
        left join eor_contracts as eorc
            on eort.eor_contract_id = eorc.eor_contract_id
        left join fact_contracts as fact
            on eorc.contract_id = fact.contract_id
        left join dim_org as org
            on fact.organization_id = org.organization_id
        left join jira_tickets as jira
            on fact.organization_id = jira.organization_id
        left join vitally_accounts as vit
            on fact.organization_id = vit.organization_id
)

select *
from final
