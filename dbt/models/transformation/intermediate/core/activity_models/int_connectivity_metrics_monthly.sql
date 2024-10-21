-- int_connectivity_metrics_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with active_orgs_monthly as (

    select distinct
        organization_id,
        reporting_month
    from {{ ref('int_organization_contracts_monthly') }}
    where
        contracts_active_monthly > 0
        and (organization_id is not null and organization_id != 'no_organization_attributed')

),

integration_metrics as (

    select
        organization_id,
        activity_month as reporting_month,
        max(coalesce(integration_built_by = 'deel', false)) as has_active_deel_integration,
        max(coalesce(integration_built_by = 'partner', false)) as has_active_partner_integration,
        count_if(integration_built_by = 'deel') as count_active_deel_integrations,
        count_if(integration_built_by = 'partner') as count_active_partner_integrations
    from {{ ref('int_integration_activities_stitched') }}
    where is_active = true
    group by all

),

api_metrics as (

    select
        organization_id,
        reporting_month,
        has_active_api_usage,
        sum(count_api_requests) as count_api_requests,
        sum(count_webhook_subs) as count_webhook_subs
    from {{ ref('int_organization_api_monthly') }}
    where
        has_active_api_usage = true
        and request_type in ('direct', 'indirect')
    group by all

),

api_gmv as (

    select
        organization_id,
        date_trunc('month', processed_at) as reporting_month,
        sum(gmv_amount_usd) as api_gmv_usd
    from {{ ref('int_api_gmv') }}
    group by all

),

ai_metrics as (

    select
        organization_id,
        reporting_month,
        has_active_ai_usage,
        count_active_ai_users,
        count_ai_conversations
    from {{ ref('int_organization_deel_ai_monthly') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['active_orgs_monthly.reporting_month', 'active_orgs_monthly.organization_id']) }} as unique_key,
        active_orgs_monthly.organization_id,
        active_orgs_monthly.reporting_month,

        coalesce(integration_metrics.has_active_deel_integration, false) as has_active_deel_integration,
        coalesce(integration_metrics.has_active_partner_integration, false) as has_active_partner_integration,
        coalesce(integration_metrics.count_active_deel_integrations, 0) as count_active_deel_integrations,
        coalesce(integration_metrics.count_active_partner_integrations, 0) as count_active_partner_integrations,

        coalesce(api_metrics.has_active_api_usage, false) as has_active_api_usage,
        coalesce(api_metrics.count_api_requests, 0) as count_api_requests,
        coalesce(api_metrics.count_webhook_subs, 0) as count_webhook_subs,
        coalesce(api_gmv.api_gmv_usd, 0) as api_gmv_usd,

        coalesce(ai_metrics.has_active_ai_usage, false) as has_active_ai_usage,
        coalesce(ai_metrics.count_active_ai_users, 0) as count_active_ai_users,
        coalesce(ai_metrics.count_ai_conversations, 0) as count_ai_conversations

    from active_orgs_monthly
        left join integration_metrics
            on
                active_orgs_monthly.organization_id = integration_metrics.organization_id
                and active_orgs_monthly.reporting_month = integration_metrics.reporting_month
        left join api_metrics
            on
                active_orgs_monthly.organization_id = api_metrics.organization_id
                and active_orgs_monthly.reporting_month = api_metrics.reporting_month
        left join api_gmv
            on
                active_orgs_monthly.organization_id = api_gmv.organization_id
                and active_orgs_monthly.reporting_month = api_gmv.reporting_month
        left join ai_metrics
            on
                active_orgs_monthly.organization_id = ai_metrics.organization_id
                and active_orgs_monthly.reporting_month = ai_metrics.reporting_month
    where
        integration_metrics.organization_id is not null
        or api_metrics.organization_id is not null
        or api_gmv.organization_id is not null
        or ai_metrics.organization_id is not null

)

select *
from final
