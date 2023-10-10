-- fact_integrations_org_activity.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with integrations_activity as (
    select *
    from {{ ref('int_integrations_activity') }}
    where is_month_last_day_or_now = true
),

intermediate as (
    select
        date_trunc('month', date) as activity_month,
        organization_id,
        activated_at,
        integration_id,
        case when category = 'ats' then type
        end as ats_integration,
        case when category = 'bookkeeping' then type
        end as bookkeeping_integration,
        case when category = 'company communications' then type
        end as communications_integration,
        case when category = 'expense management' then type
        end as expense_integration,
        case when category = 'hris' then type
        end as hris_integration,
        case when category = 'sso' then type
        end as sso_integration
    from integrations_activity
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

        -- Numerics
        -- Booleans
        true as has_integration,
        count(distinct iff(activated_at is not null, integration_id, null)) > 0 as has_active_integration,

        -- Dates
        activity_month

        -- Timestamps
        -- Semi-structured data
    from intermediate
    group by organization_id, activity_month
)

select *
from final
