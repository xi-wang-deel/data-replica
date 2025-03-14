-- alert_calendar_health_checks.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with org_csms as (
    select distinct csm_email
    from {{ ref('dim_organization') }}
),

csm_slack_user_id as (
    select
        ddc.manager_work_email,
        ddc.manager_slack_user_id,
        ddc.work_email as csm_work_email,
        ddc.slack_user_id as csm_slack_user_id
    from {{ ref('dim_deelers_categorization') }} as ddc
        inner join org_csms
            on ddc.work_email = org_csms.csm_email
),

final as (
    select
        csm_slack.manager_work_email,
        csm_slack.manager_slack_user_id,
        csm_slack.csm_slack_user_id,
        org.csm_email,
        pc.payroll_legal_entity_id as entity_id,
        pc.payroll_legal_entity_country_code as entity_country_code,
        le.legal_entity_name as entity_name,
        org.name as organization_name,
        pc.payroll_cycle_reference as cycle_reference,
        pc.cycle_start_date,
        'https://admin.deel.network/organizations/'
        || le.organization_id
        || '/entities/'
        || pc.payroll_legal_entity_id
        || '/payroll-group/'
        || pc.payroll_settings_id
        || '/calendar'
            as calendar_link,
        case
            when pc.is_missing_payroll_calendar then 'Calendar is missing'
            when pc.has_calendar_date_above_threshold then 'Calendar date 61+ days after cycle start date'
            when pc.has_calendar_date_before_start_date then 'Calendar date 30+ days before cycle start date'
            when pc.is_payroll_calendar_wrong_order then 'Calendar date in incorrect order'
        end as calendar_health_check

    from {{ ref('fact_payroll_cycles') }} as pc
        inner join {{ ref('dim_legal_entity') }} as le
            on pc.payroll_legal_entity_id = le.legal_entity_id
        inner join {{ ref('dim_organization') }} as org
            on le.organization_id = org.organization_id
        inner join csm_slack_user_id as csm_slack
            on org.csm_email = csm_slack.csm_work_email
    where
        pc.has_payroll_calendar_issue
        and pc.cycle_start_date between current_date and current_date + interval '3 month'
)

select *
from final
