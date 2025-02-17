-- alert_contracts_missing_payroll_group.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with employments as (
    select
        payroll_legal_entity_id,
        contract_oid
    from {{ ref('dim_gp_employments') }}
    where
        contract_status = 'in_progress'
        and payroll_settings_id is null
),

active_entities as (
    select
        payroll_legal_entity_id,
        legal_entity_name,
        organization_id,
        country_code
    from {{ ref('dim_gp_entities') }}
    where
        is_payroll_entity_active
),

gp_payroll_cycles as (
    select payroll_legal_entity_id
    from {{ ref('fact_payroll_cycles') }}
    where
        experience_type = 'GP'
),

organizations as (
    select
        organization_id,
        name as organization_name,
        csm,
        csm_email
    from {{ ref('dim_organization') }}
    where
        csm is not null
),

countries as (
    select
        alpha_2,
        country_name
    from {{ ref('dim_gp_countries') }}
),

slack_users as (
    select
        work_email,
        slack_user_id as csm_slack_user_id
    from {{ ref('dim_deelers_categorization') }}
),

contracts_without_pg_info as (
    select distinct
        employments.contract_oid,
        'https://admin.deel.network/contracts/' || employments.contract_oid as contract_url,
        organizations.organization_name,
        active_entities.legal_entity_name,
        coalesce(countries.country_name, '') as country,
        organizations.csm,
        slack_users.csm_slack_user_id
    from employments
        inner join active_entities on employments.payroll_legal_entity_id = active_entities.payroll_legal_entity_id
        inner join gp_payroll_cycles on active_entities.payroll_legal_entity_id = gp_payroll_cycles.payroll_legal_entity_id
        inner join organizations on active_entities.organization_id = organizations.organization_id
        left join countries on active_entities.country_code = countries.alpha_2
        inner join slack_users on organizations.csm_email = slack_users.work_email
),

slack_alert as (
    select
        '*:loudspeaker: Contract Missing Payroll Group*' || '\n'
        || '- Contract OID: *' || contract_oid || '* [(view contract)](' || contract_url || ')' || '\n'
        || '- Organization: *' || organization_name || '*\n'
        || '- Entity: *' || legal_entity_name || '*\n'
        || '- Country: *' || country || '*\n'
        || '- CSM: *' || '<@' || csm_slack_user_id || '>*'
            as message
    from contracts_without_pg_info
)

select *
from slack_alert
