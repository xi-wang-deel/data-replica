-- int_organization_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core', 'product_usage']
  )
}}

with daily_organization_spine as ( -- import date / contract_id values for date spine
    select
        reporting_date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    where organization_id != 'no_organization_attributed'
    group by all
),

deel_ai__count_deel_ai_conversations as (
    select
        created_at::date as start_date,
        created_at::date as end_date, -- measuring occurrence as instance in time
        organization_id,
        'ai' as feature_category,
        'deel_ai' as feature_name,
        'count_deel_ai_conversations' as metric_name,
        count(distinct conversation_id) as metric_result
    from {{ ref('stg_deel_wiki__conversations') }}
    where user_type = 'DEEL_USER'
    group by all
),

/*  one row per activity by organization and integration_category
    organization is considered to be active for the entire month by definition */
integrations__count_active_orgs as (
    select
        activity_month as start_date,
        last_day(activity_month) as end_date,  /* end of month is considered to be the last day of activity */
        organization_id,
        'integrations' as feature_category,
        'integrations_' || replace(integration_category, ' ', '_') as feature_name,
        'count_' || integration_category || '_' || feature_category || '_org' as metric_name,
        1 as metric_result
    from {{ ref('int_integration_activities_stitched') }}
    where
        is_active = true
        and integration_built_by = 'deel'
    group by all
),

fintech__count_paid_invoices_w_billing_credits as (
    select
        created_at::date as start_date,
        created_at::date as end_date, -- measuring occurrence as instance in time
        organization_id,
        'fintech' as feature_category,
        'client_payment_billing_credits' as feature_name,
        'count_paid_invoices_w_billing_credits' as metric_name,
        count(*) as metric_result
    from {{ ref('base_invoices') }}
    where
        is_parent_invoice = true
        and status = 'paid'
        and fee_credit_applied > 0
    group by all
),

fintech__count_invoices_w_prefunded_balance as (
    select
        created_at::date as start_date,
        created_at::date as end_date, -- measuring occurrence as instance in time
        organization_id,
        'fintech' as feature_category,
        'client_payment_prefunding' as feature_name,
        'count_invoices_w_prefunded_balance' as metric_name,
        count(*) as metric_result
    from {{ ref('base_invoices') }}
    where
        status = 'paid'
        and type = 'PREPAID_FUNDING_STATEMENT'
    group by all
),

fintech__count_invoices_paid_w_netx_fee as (
    select
        i.created_at::date as start_date,
        i.created_at::date as end_date, -- measuring occurrence as instance in time
        i.organization_id,
        'fintech' as feature_category,
        'client_payment_netx_fee' as feature_name,
        'count_invoices_paid_w_netx_fee' as metric_name,
        count(*) as metric_result
    from {{ ref('stg_deel_public__service_reports') }} as sr
        left join {{ ref('base_invoices') }} as i
            on sr.invoice_id = i.invoice_id
    where
        i.status = 'paid'
        and sr.type = 'netx_fee'
    group by all
),

organization_feature_union as ( -- Union all organization feature CTE's into one table
    select *
    from deel_ai__count_deel_ai_conversations

    union all

    select *
    from fintech__count_paid_invoices_w_billing_credits

    union all

    select *
    from fintech__count_invoices_w_prefunded_balance

    union all

    select *
    from fintech__count_invoices_paid_w_netx_fee

    union all

    select *
    from integrations__count_active_orgs
),

final as ( -- Join daily_contract_spine to the contract features union cte
    select
        {{ dbt_utils.generate_surrogate_key(
            ['spine.reporting_date', 'spine.organization_id', 'ofu.feature_category', 'ofu.feature_name', 'ofu.metric_name']
        ) }} as unique_key,

        spine.reporting_date,
        spine.organization_id,

        ofu.feature_category,
        ofu.feature_name,
        ofu.metric_name,
        ofu.metric_result

    from daily_organization_spine as spine
        left join organization_feature_union as ofu
            on
                spine.reporting_date between ofu.start_date and ofu.end_date
                and spine.organization_id = ofu.organization_id
)

select *
from final
