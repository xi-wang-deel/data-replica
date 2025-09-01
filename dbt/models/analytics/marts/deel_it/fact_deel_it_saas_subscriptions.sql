-- fact_deel_it_saas_subscriptions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with saas_invoice_entries as (

    select distinct
        date_trunc('month', revenue_date) as invoice_month, -- updated to match deferral logic
        organization_id,
        true as was_subscribed
    from {{ ref('int_deel_it_invoice_entries') }}
    where invoice_entry_type = 'saas'
    qualify row_number() over (partition by organization_id order by revenue_date asc, id asc) = 1 -- get first SaaS invoice entry for each organization.
),

accounts as (

    select
        organization_id,
        company_size_segment as organization_size
    from {{ ref('int_deel_it_accounts') }}
    where
        organization_id is not null
        and company_size_segment is not null
        and idx_org_linked_reverse_seq = 1

),

months as (

    select distinct date_trunc('month', date_day) as date_month
    from {{ ref('int_deel_it_calender') }}
    where date_trunc('month', date_day) < date_trunc('month', current_date())

),

orgs as (

    select distinct organization_id
    from saas_invoice_entries

),

month_org_spine as (

    select
        months.date_month,
        orgs.organization_id
    from months as months
        cross join orgs as orgs

),

org_active_months as (

    select
        month_org_spine.date_month,
        month_org_spine.organization_id,
        coalesce(saas_invoice_entries.was_subscribed, false) as was_subscribed
    from month_org_spine as month_org_spine
        left join saas_invoice_entries as saas_invoice_entries
            on
                month_org_spine.date_month = saas_invoice_entries.invoice_month
                and month_org_spine.organization_id = saas_invoice_entries.organization_id

),

lagged_subscriptions as (

    select
        org_active_months.date_month,
        org_active_months.organization_id,
        org_active_months.was_subscribed,
        lag(org_active_months.was_subscribed, 1) over (
            partition by org_active_months.organization_id
            order by org_active_months.date_month
        ) as was_subscribed_prior_month
    from org_active_months as org_active_months

),

activated_and_churned as (

    select
        lagged_subscriptions.date_month,
        lagged_subscriptions.organization_id,
        accounts.organization_size,
        lagged_subscriptions.was_subscribed,
        lagged_subscriptions.was_subscribed_prior_month,
        coalesce(
            lagged_subscriptions.was_subscribed_prior_month = true
            and lagged_subscriptions.was_subscribed = false,
            false
        ) as has_churned,
        coalesce(
            lagged_subscriptions.was_subscribed_prior_month = false
            and lagged_subscriptions.was_subscribed = true,
            false
        ) as has_activated
    from lagged_subscriptions as lagged_subscriptions
        left join accounts as accounts
            on lagged_subscriptions.organization_id = accounts.organization_id

),

org_latest_churn as (

    select
        act_and_churned.organization_id,
        max(act_and_churned.date_month) as latest_date_month,
        max(case when act_and_churned.has_churned then act_and_churned.date_month end) as latest_churn_date,
        max(case when act_and_churned.has_activated then act_and_churned.date_month end) as latest_activation_date
    from activated_and_churned as act_and_churned
    group by act_and_churned.organization_id

),

subscriptions as (

    select
        {{ dbt_utils.generate_surrogate_key(
            ['act_and_churned.organization_id', 'act_and_churned.date_month']
        ) }} as unique_key,
        act_and_churned.date_month,
        act_and_churned.organization_id,
        act_and_churned.organization_size,
        act_and_churned.was_subscribed,
        act_and_churned.was_subscribed_prior_month,
        act_and_churned.has_churned,
        act_and_churned.has_activated,
        org_latest_churn.latest_churn_date,
        org_latest_churn.latest_activation_date,
        case
            when org_latest_churn.latest_churn_date is not null and org_latest_churn.latest_activation_date is null then true
            when org_latest_churn.latest_churn_date is null and org_latest_churn.latest_activation_date is not null then false
            when org_latest_churn.latest_churn_date is null and org_latest_churn.latest_activation_date is null then false
            when org_latest_churn.latest_churn_date > org_latest_churn.latest_activation_date then true
        end as is_currently_churned,
        org_latest_churn.latest_date_month = act_and_churned.date_month as is_latest_date_month
    from activated_and_churned as act_and_churned
        left join org_latest_churn as org_latest_churn
            on act_and_churned.organization_id = org_latest_churn.organization_id

),

final as (

    select
        -- ids
        unique_key,
        organization_id,

        -- strings
        organization_size,

        -- booleans
        has_activated,
        has_churned,
        is_currently_churned,
        is_latest_date_month,
        was_subscribed,
        was_subscribed_prior_month,

        -- dates
        date_month,
        latest_activation_date,
        latest_churn_date

    from subscriptions

)

select * from final
