-- fact_integrations_org_activity.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE!
with integrations_activity as (
    select *
    from {{ ref('int_integrations_activity') }}
    where is_month_last_day_or_now = true
),

intermediate as (
    select
        date_trunc('month', date) as activity_month,
        organization_id,
        date_trunc('month', activated_at) as activated_at_month,
        integration_id,
        iff(category = 'ats', type, null) as ats_integration,
        iff(category = 'bookkeeping', type, null) as bookkeeping_integration,
        iff(category = 'company communications', type, null) as communications_integration,
        iff(category = 'expense management', type, null) as expense_integration,
        iff(category = 'hris', type, null) as hris_integration,
        iff(category = 'sso', type, null) as sso_integration,
        iff(category = 'calendar', type, null) as calendar_integration,
        iff(category = 'equity', type, null) as equity_integration,
        category,
        type,
        row_number() over (partition by organization_id, date_trunc('month', created_at) order by created_at) as row_num,
        'integrated' as activity_type
    from integrations_activity
    union all
    select
        date_trunc('month', activated_at) as activity_month,
        organization_id,
        date_trunc('month', activated_at) as activated_at_month,
        integration_id,
        iff(category = 'ats', type, null) as ats_integration,
        iff(category = 'bookkeeping', type, null) as bookkeeping_integration,
        iff(category = 'company communications', type, null) as communications_integration,
        iff(category = 'expense management', type, null) as expense_integration,
        iff(category = 'hris', type, null) as hris_integration,
        iff(category = 'sso', type, null) as sso_integration,
        iff(category = 'calendar', type, null) as calendar_integration,
        iff(category = 'equity', type, null) as equity_integration,
        category,
        type,
        row_number() over (partition by organization_id, activity_month order by activated_at) as row_num,
        'activated' as activity_type
    from integrations_activity
    where activated_at is not null
),

final as (
    select
        -- IDs
        organization_id,

        -- Strings
        -- one org can have two integrations in the same category
        nullif(listagg(distinct ats_integration, ', '), '') as ats_integrations,
        nullif(listagg(distinct bookkeeping_integration, ', '), '') as bookkeeping_integrations,
        nullif(listagg(distinct communications_integration, ', '), '') as communications_integrations,
        nullif(listagg(distinct expense_integration, ', '), '') as expense_integrations,
        nullif(listagg(distinct hris_integration, ', '), '') as hris_integrations,
        nullif(listagg(distinct sso_integration, ', '), '') as sso_integrations,
        nullif(listagg(distinct calendar_integration, ', '), '') as calendar_integrations,
        nullif(listagg(distinct equity_integration, ', '), '') as equity_integrations,
        -- category of first (active) integration
        nullif(listagg(iff(activity_type = 'integrated' and row_num = 1, category, null), ', '), '') as category_first_integration,
        nullif(listagg(iff(activity_type = 'activated' and row_num = 1, category, null), ', '), '') as category_first_active_integration,
        -- type of first integration
        nullif(listagg(iff(activity_type = 'integrated' and row_num = 1, type, null), ', '), '') as type_first_integration,
        nullif(listagg(iff(activity_type = 'activated' and row_num = 1, type, null), ', '), '') as type_first_active_integration,

        -- Numerics
        -- Booleans
        true as has_integration,
        count(distinct iff(
            activity_type = 'activated'
            or (activity_type = 'integrated' and activity_month >= activated_at_month),
            integration_id, null
        )) > 0 as has_active_integration,
        row_number() over (partition by organization_id order by activity_month asc) = 1
        or datediff(month, lag(activity_month, 1) over (partition by organization_id order by activity_month asc), activity_month) != 1
            as has_new_1st_integration,
        has_active_integration
        and (
            row_number() over (partition by organization_id order by activity_month asc) = 1
            or not lag(has_active_integration, 1) over (partition by organization_id order by activity_month asc)
            or datediff(month, lag(activity_month, 1) over (partition by organization_id order by activity_month asc), activity_month) != 1)
            as has_new_1st_active_integration,

        --Integration type specific booleans
        count(distinct iff(
            ats_integration is not null and activity_type = 'activated'
            or (ats_integration is not null and activity_type = 'integrated' and activity_month >= activated_at_month),
            integration_id, null
        )) > 0 as has_active_ats_integration,
        count(distinct iff(
            bookkeeping_integration is not null and activity_type = 'activated'
            or (bookkeeping_integration is not null and activity_type = 'integrated' and activity_month >= activated_at_month),
            integration_id, null
        )) > 0 as has_active_bookkeeping_integration,
        count(distinct iff(
            communications_integration is not null and activity_type = 'activated'
            or (communications_integration is not null and activity_type = 'integrated' and activity_month >= activated_at_month),
            integration_id, null
        )) > 0 as has_active_communications_integration,
        count(distinct iff(
            expense_integration is not null and activity_type = 'activated'
            or (expense_integration is not null and activity_type = 'integrated' and activity_month >= activated_at_month),
            integration_id, null
        )) > 0 as has_active_expense_integration,
        count(distinct iff(
            hris_integration is not null and activity_type = 'activated'
            or (hris_integration is not null and activity_type = 'integrated' and activity_month >= activated_at_month),
            integration_id, null
        )) > 0 as has_active_hris_integration,
        count(distinct iff(
            sso_integration is not null and activity_type = 'activated'
            or (sso_integration is not null and activity_type = 'integrated' and activity_month >= activated_at_month),
            integration_id, null
        )) > 0 as has_active_sso_integration,
        count(distinct iff(
            calendar_integration is not null and activity_type = 'activated'
            or (calendar_integration is not null and activity_type = 'integrated' and activity_month >= activated_at_month),
            integration_id, null
        )) > 0 as has_active_calendar_integration,
        count(distinct iff(
            equity_integration is not null and activity_type = 'activated'
            or (equity_integration is not null and activity_type = 'integrated' and activity_month >= activated_at_month),
            integration_id, null
        )) > 0 as has_active_equity_integration,

        -- Dates
        activity_month

        -- Timestamps
        -- Semi-structured data
    from intermediate
    group by organization_id, activity_month
)

select *
from final
