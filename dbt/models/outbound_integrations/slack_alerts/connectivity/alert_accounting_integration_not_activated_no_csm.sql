-- alert_accounting_integration_not_activated_no_csm

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with unactivated_accounting_integrations as (

    select
        integration_id,
        organization_id,
        iff(
            integration_name = 'xero_v2', 'Xero 2.0', initcap(integration_name)
        ) as integration_name,
        integration_connected_at
    from {{ ref('fact_integrations') }}
    where
        integration_category = 'accounting'
        -- integrations that passed 6-week threshold in the last 7 days
        and integration_connected_at between dateadd(week, -6, current_date - 7) and dateadd(week, -6, current_date)
        and integration_deleted_at is null
        and integration_activated_at is null

),

organizations as (

    select
        organization_id,
        name as org_name,
        csm,
        csm_email,
        initcap(poc_first_name) as poc_first_name,
        initcap(poc_last_name) as poc_last_name,
        lower(poc_email) as poc_email
    from {{ ref('dim_organization') }}

),

slack_users as (

    select
        work_email,
        slack_user_id
    from {{ ref('dim_deelers_categorization') }}

),

integration_alerts as (

    select distinct
        integrations.organization_id,
        slack_users.slack_user_id,
        organizations.org_name,
        integrations.integration_name,
        organizations.poc_first_name || ' ' || organizations.poc_last_name as poc_name,
        organizations.poc_email
    from unactivated_accounting_integrations as integrations
        inner join organizations
            on integrations.organization_id = organizations.organization_id
        left join slack_users
            on organizations.csm_email = slack_users.work_email

),

final as (

    select -- noqa: disable=all
        org_name as "Organization Name",
        integration_name as "Integration",
        poc_name as "POC Name",
        poc_email as "POC Email"
    from integration_alerts
    where slack_user_id is null -- Keep only rows with no Slack user ID
    order by 2, 1

)

select *
from final
