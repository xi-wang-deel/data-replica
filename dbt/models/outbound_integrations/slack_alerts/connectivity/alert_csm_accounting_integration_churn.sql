-- alert_csm_accounting_integration_churn

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with accounting_integrations_churn as (

    select
        integration_id,
        organization_id,
        initcap(integration_name) as integration_name,
        is_accounting_integration_churned,
        deleted_month
    from {{ ref('fact_integration_monthly_activity') }} as churn
    -- Filter to churns or deletions occurred in the previous month
    where
        activity_month = date_trunc('month', dateadd(month, -1, current_date))
        and integration_category = 'accounting'
        and (
            is_accounting_integration_churned = true
            or deleted_month = date_trunc('month', dateadd(month, -1, current_date))
        )
        -- Exclude churns where the same organization still has active integrations of the same type
        and not exists (
            select 1
            from {{ ref('fact_integration_monthly_activity') }} as active
            where
                active.organization_id = churn.organization_id
                and active.integration_name = churn.integration_name
                and active.activity_month = date_trunc('month', dateadd(month, -1, current_date))
                and active.integration_category = 'accounting'
                and active.is_accounting_integration_churned = false
                and active.deleted_month is null
        )

),

organizations as (

    select
        organization_id,
        name as org_name,
        csm,
        csm_email,
        initcap(poc_first_name) as poc_first_name,
        initcap(poc_last_name) as poc_last_name
    from {{ ref('dim_organization') }}

),

slack_users as (

    select
        work_email,
        slack_user_id
    from {{ ref('dim_deelers_categorization') }}

),

dedupped_alerts as (

    select distinct
        churn.organization_id,
        churn.integration_name,
        organizations.org_name,
        organizations.csm,
        organizations.csm_email,
        organizations.poc_first_name,
        organizations.poc_last_name,
        slack_users.slack_user_id
    from accounting_integrations_churn as churn
        inner join organizations
            on churn.organization_id = organizations.organization_id
        inner join slack_users  -- Only include CSMs with slack_user_id
            on organizations.csm_email = slack_users.work_email

),

final as (  -- Combine messages for each Slack user

    select
        slack_user_id,
        csm,
        -- noqa: disable=all
        listagg(
            ':warning: *Accounting Integration Churn Detected*\n\n' ||

            'Hey ' || coalesce('<@' || slack_user_id || '>', '<@U05M68KB188> and <@U08C70ZFSL8>') ||
            ', your client *' || org_name || '* has churned from their *' || integration_name || '* integration.\n' ||
            'It means they either disconnected the integration altogether or haven’t synced anything since the last 3 months. ' ||
            'If this is not a Deel churn, please reach out to your POCs via Slack or email with the following message:\n\n' ||
            '> Hi ' || poc_first_name || ' ' || poc_last_name || ',\n' ||
            '> \n' ||
            '> I saw that you recently stopped using the ' || integration_name || ' accounting integration, and I''d really appreciate a minute of your time to understand why. Could you share:\n' ||
            '> \n' ||
            '> • What was the main reason for disconnecting?\n' ||
            '> • Are you by any chance switching to a different bookkeeping platform?\n' ||
            '> • Was there a feature or workflow missing that made it difficult to continue?\n' ||
            '> \n' ||
            '> Your input is invaluable for us.\n' ||
            '> Best,\n\n' ||

            'If you plan to reach out via email, please cc accounting-integrations@deel.com.\n' ||
            'If Slack, please tag <@U05M68KB188> and <@U08C70ZFSL8>.'
        ) as message
    from dedupped_alerts
    group by 1, 2

)

select message
from final
