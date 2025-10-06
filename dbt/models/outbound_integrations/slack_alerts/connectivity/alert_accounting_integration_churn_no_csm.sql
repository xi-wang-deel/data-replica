-- alert_accounting_integration_churn_no_csm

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

joined as (

    select distinct
        churn.organization_id,
        orgs.org_name,
        churn.integration_name,
        orgs.poc_first_name,
        orgs.poc_last_name,
        orgs.poc_email,
        orgs.csm_email,
        slack_users.slack_user_id
    from accounting_integrations_churn as churn
        inner join organizations as orgs
            on churn.organization_id = orgs.organization_id
        left join slack_users
            on orgs.csm_email = slack_users.work_email

),

final as (

    select
        org_name as organization_name,
        integration_name as integration,
        poc_first_name || ' ' || poc_last_name as poc_name,
        poc_email
    from joined
    where slack_user_id is null -- Keep only rows with no Slack user ID
    order by 2, 1

)

select *
from final
