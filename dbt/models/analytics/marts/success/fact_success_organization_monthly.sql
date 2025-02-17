-- fact_success_organization_monthly.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

/**********************************************************************
**                          IMPORTING CTEs                           **
**********************************************************************/

-- Permanent comments
----- Temporary comments

-- Use int_retention_organization_monthly as the spine
with int_retention_organization_monthly as (
    select
        unique_key,
        reporting_month,
        organization_id,
        is_under_500_usd,
        saas_revenue_activity_type,
        is_active_end_of_month,
        revenue_usd as revenue_usd_0m,
        saas_revenue_usd as saas_revenue_usd_0m,
        mrr_at_risk_mom,
        mrr_churned_mom,
        mrr_contracted_mom,
        mrr_expanded_mom,
        mrr_new_mom,
        mrr_returned_mom,
        mrr_won_back_mom,
        orgs_at_risk_mom as is_at_risk,
        orgs_churn_mom as is_churn,
        orgs_flat_mom as is_flat,
        orgs_price_down_mom as is_price_down,
        orgs_price_up_mom as is_price_up,
        orgs_new_business_mom as is_new_business,
        orgs_return_mom as is_return,
        orgs_win_back_mom as is_win_back

    from
        {{ ref('int_retention_organization_monthly') }}
),

dim_date as (
    select *

    from
        {{ ref('dim_date') }}

    where
        is_month_last_day_or_now = 1
),

-- Retrieve information on org Engagement
engagement as (
    select
        date_trunc('month', reporting_date) as reporting_month,
        reporting_date,
        organization_id,
        client_engagement_status,
        has_slack_channel,
        case
            when not is_active_in_month then '0. Inactive'
            when has_order_form then '5. Has Order Form'
            when client_engagement_status = 'golden_expanding' then '4. Golden / Expanding'
            when client_engagement_status in ('golden_growing', 'golden_flat') then '3. Golden / Not Expanding'
            when client_engagement_status in ('high_engagement', 'low_engagement') then '2. Engaged / Not Golden'
            when client_engagement_status = 'disengaged' then '1. Disengaged'
        end as csm_engagement_framework_status,
        case
            when has_slack_channel then 'Slack Engagement'
            when is_high_engagement then 'High Engagement'
            when is_low_engagement then 'Low Engagement'
            when is_disengaged then 'Disengaged'
        end as engagement_strength,
        engagement_window_length,
        days_since_last_activity,
        days_since_last_non_email_activity

    from
        {{ ref('int_organization_engagement_daily') }} as ioed
        inner join dim_date as dd
            on
                ioed.reporting_date = dd.date
                and dd.is_month_last_day_or_now
),

-- Retrieve information on Tech Stack
cs_tech_stack as (
    select 
        *,
        date_trunc(month,reporting_date) as reporting_month
    
    from
        {{ ref('cs_tech_stack') }} as cts
        inner join dim_date as dd
            on
                cts.reporting_date = dd.date
                and dd.is_month_last_day_or_now
),

-- Retrieve info on Salesforce users
salesforce_users as (
    select
        user_id,
        name,
        manager_name

    from
        {{ ref('salesforce_users') }}
),

-- Check the dates where each org had a valid order form in admin
order_forms as (
    select distinct
        date_trunc('month', dd.date) as reporting_month,
        icsof.organization_id,

    from
        {{ ref('int_customer_success_order_forms') }} as icsof
        inner join dim_date as dd
            on
                icsof.start_date <= dd.date
                and icsof.end_date >= dd.date
),

-- Check if org is golden each day
golden_deel as (
    select
        reporting_month,
        to_varchar(organization_id) as organization_id,
        is_organization_golden as is_golden_organization,
        golden_deel_points as total_golden_points,
        golden_threshold

    from
        {{ ref('int_organization_golden_deel_monthly') }}
),

-- Retrieve SaaS revenue generating primary products
monthly_products as (
    select
        reporting_month,
        organization_id,
        count(
            distinct iff(
                primary_product_code not in ('no_primary_product_attributed', 'pysp', 'pyg') and saas_revenue_usd > 0, primary_product_code, null
            )
        ) as num_saas_generating_primary_products,
        listagg(
            distinct iff(
                primary_product_code not in ('no_primary_product_attributed', 'pysp', 'pyg') and saas_revenue_usd > 0, primary_product_code, null
            ),
            ' | '
        ) within group (order by 1) as saas_generating_primary_product_codes

    from
        {{ ref('int_organization_revenue_monthly') }}

    group by all
),

-- Retrieve Gainsight client history
int_gainsight_snapshots_monthly as (
    select
        *,
        first_value(csm_client_segment) over (
            partition by organization_id
            order by reporting_month desc
            rows between unbounded preceding and unbounded following
        ) as csm_client_segment_current

    from
        {{ ref('int_gainsight_snapshots_monthly') }}
),

-- Retrieve a monthly snapshot of the accounts
int_salesforce_accounts_daily as (
    select
        date_trunc('month', isad.partition_date) as reporting_month,
        isad.partition_date as reporting_date,
        isad.account_id,
        isad.organization_id,
        isad.account_csm_id as csm_id,
        first_value(account_csm_id) over (
            partition by account_id
            order by reporting_month desc
            rows between unbounded preceding and unbounded following
        ) as csm_id_current

    from
        {{ ref('int_salesforce_accounts_daily') }} as isad
        inner join dim_date as dd
            on
                isad.partition_date = dd.date
                and dd.is_month_last_day_or_now
),

-- Retrieve a monthly snapshot of overdue invoices
int_cached_overdue_invoices as (
    select
        date_trunc('month', due_date) as reporting_month,
        to_varchar(organization_id) as organization_id,
        count(distinct invoice_id) as overdue_invoices_count,
        sum(amount_usd) as overdue_invoices_amount

    from
        {{ ref('int_cached_overdue_invoices') }}

    where
        --fcc.is_current_state
        money_received_at is null
        and not is_written_off

    group by all
),

-- Retrieve a monthly overview on escalations created
----- CREATE INT TABLE AND REFERENCE HERE
int_escalations_organization_monthly as (
    select *

    from
        {{ ref('int_escalations_organization_monthly') }}
),

-- Retrieve high-growth flags
int_high_growth_monthly_activity as (
    select *

    from
        {{ ref('int_high_growth_monthly_activity') }}
),


-- Retrieve a worker-level monthly snapshot of retention metrics
int_retention_worker_monthly as (
    select
        reporting_month,
        organization_id,
        sum(workers_active_start_of_month) as workers_active_start_of_month,
        sum(workers_at_risk_mom) as workers_at_risk_mom,
        sum(workers_churn_mom) as workers_churn_mom,
        sum(workers_flat_mom) as workers_flat_mom,
        sum(workers_upgrade_mom) as workers_upgrade_mom,
        sum(workers_downgrade_mom) as workers_downgrade_mom,
        sum(workers_new_business_mom) as workers_new_business_mom,
        sum(workers_return_mom) as workers_return_mom,
        sum(workers_win_back_mom) as workers_win_back_mom,
        sum(mrr_at_risk_mom) as mrr_at_risk_workers_mom,
        sum(mrr_churned_mom) as mrr_churned_workers_mom,
        sum(mrr_contracted_mom) as mrr_contracted_workers_mom,
        sum(mrr_expanded_mom) as mrr_expanded_workers_mom,
        sum(mrr_new_mom) as mrr_new_workers_mom,
        sum(mrr_returned_mom) as mrr_returned_workers_mom,
        sum(mrr_won_back_mom) as mrr_won_back_workers_mom

    from
        {{ ref('int_retention_worker_monthly') }}

    group by all
),

/**********************************************************************
**                         CALCULATION CTEs                          **
**********************************************************************/

-- Retrieve revenue for previous months
irom_lagged as (
    select
        *,
        ----- These can potentially be replaced by a loop instead
        lag(revenue_usd_0m, 1, 0) over (partition by organization_id order by reporting_month desc) as revenue_usd_m1,
        --lag(revenue_usd_0m, 3, 0) over (partition by organization_id order by reporting_month desc) as revenue_usd_m3,
        --lag(revenue_usd_0m, 6, 0) over (partition by organization_id order by reporting_month desc) as revenue_usd_m6,
        lag(revenue_usd_0m, 12, 0) over (partition by organization_id order by reporting_month desc) as revenue_usd_m12,
        lag(saas_revenue_usd_0m, 1, 0) over (partition by organization_id order by reporting_month desc) as saas_revenue_usd_m1,
        --lag(saas_revenue_usd_0m, 3, 0) over (partition by organization_id order by reporting_month desc) as saas_revenue_usd_m3,
        --lag(saas_revenue_usd_0m, 6, 0) over (partition by organization_id order by reporting_month desc) as saas_revenue_usd_m6,
        lag(saas_revenue_usd_0m, 12, 0) over (partition by organization_id order by reporting_month desc) as saas_revenue_usd_m12

    from
        int_retention_organization_monthly
),

-- TODO: Add high growth client tracking dimensions
final as (
    select
        -- IDs --
        iroml.unique_key,
        iroml.organization_id,
        isad.account_id,
        isad.csm_id_current,
        isad.csm_id as csm_id,

        -- Dates / Timestamps --
        iroml.reporting_month,

        -- Booleans --
        iroml.is_under_500_usd,
        iroml.is_active_end_of_month,
        iroml.is_at_risk,
        iroml.is_churn,
        iroml.is_flat,
        iroml.is_price_down,
        iroml.is_price_up,
        iroml.is_new_business,
        iroml.is_return,
        iroml.is_win_back,
        e.has_slack_channel,
        ofs.organization_id is not null as has_order_form,
        gd.is_golden_organization,
        ihgma.is_high_growth_client_3m_based_on_initial_segment,
        ihgma.is_high_growth_client_6m_based_on_initial_segment,
        ihgma.is_high_growth_client_12m_based_on_initial_segment,

        -- Strings --
        iroml.saas_revenue_activity_type,
        e.client_engagement_status,
        e.csm_engagement_framework_status,
        e.engagement_strength,
        igsm.csm_client_segment_current,
        su1.name as csm_name_current,
        su1.manager_name as csm_manager_name_current,
        mp.saas_generating_primary_product_codes,
        igsm.csm_client_segment as csm_client_segment,
        su2.name as csm_name,
        su2.manager_name as csm_manager_name,

        -- Numeric --
        iroml.revenue_usd_0m,
        iroml.saas_revenue_usd_0m,
        iroml.mrr_at_risk_mom,
        iroml.mrr_churned_mom,
        iroml.mrr_contracted_mom,
        iroml.mrr_expanded_mom,
        iroml.mrr_new_mom,
        iroml.mrr_returned_mom,
        iroml.mrr_won_back_mom,
        iroml.revenue_usd_m1,
        iroml.revenue_usd_m12,
        iroml.saas_revenue_usd_m1,
        iroml.saas_revenue_usd_m12,
        e.engagement_window_length,
        e.days_since_last_activity,
        e.days_since_last_non_email_activity,
        gd.total_golden_points,
        gd.golden_threshold,
        mp.num_saas_generating_primary_products,
        icoi.overdue_invoices_count,
        icoi.overdue_invoices_amount,
        ieom.total_escalations,
        ieom.open_escalations,
        ieom.closed_escalations,
        ieom.total_days_to_close,
        ieom.avg_days_to_close,
        irwm.workers_active_start_of_month,
        irwm.workers_at_risk_mom,
        irwm.workers_churn_mom,
        irwm.workers_flat_mom,
        irwm.workers_upgrade_mom,
        irwm.workers_downgrade_mom,
        irwm.workers_new_business_mom,
        irwm.workers_return_mom,
        irwm.workers_win_back_mom,
        irwm.mrr_at_risk_workers_mom,
        irwm.mrr_churned_workers_mom,
        irwm.mrr_contracted_workers_mom,
        irwm.mrr_expanded_workers_mom,
        irwm.mrr_new_workers_mom,
        irwm.mrr_returned_workers_mom,
        irwm.mrr_won_back_workers_mom

    from irom_lagged as iroml
        left join engagement as e
            on
                iroml.organization_id = e.organization_id
                and iroml.reporting_month = e.reporting_month
        left join cs_tech_stack as cts
            on
                iroml.organization_id = cts.organization_id
                and iroml.reporting_month = cts.reporting_month
        left join order_forms as ofs
            on
                iroml.organization_id = ofs.organization_id
                and iroml.reporting_month = ofs.reporting_month
        left join golden_deel as gd
            on
                iroml.organization_id = gd.organization_id
                and iroml.reporting_month = gd.reporting_month
        left join monthly_products as mp
            on
                iroml.organization_id = mp.organization_id
                and iroml.reporting_month = mp.reporting_month
        left join int_gainsight_snapshots_monthly as igsm
            on
                iroml.organization_id = igsm.organization_id
                and iroml.reporting_month = igsm.reporting_month
        left join int_salesforce_accounts_daily as isad
            on
                iroml.organization_id = isad.organization_id
                and iroml.reporting_month = isad.reporting_month
        left join salesforce_users as su1
            on isad.csm_id_current = su1.user_id
        left join salesforce_users as su2
            on isad.csm_id = su2.user_id
        -- we might still want to join this on looker in order to have drill-downs
        left join int_cached_overdue_invoices as icoi
            on
                iroml.organization_id = icoi.organization_id
                and iroml.reporting_month = icoi.reporting_month
        -- we might still want to join this on looker in order to have drill-downs
        left join int_escalations_organization_monthly as ieom
            on
                iroml.organization_id = ieom.organization_id
                and iroml.reporting_month = ieom.issue_creation_month
        left join int_high_growth_monthly_activity as ihgma
            on
                iroml.organization_id = ihgma.organization_id
                and iroml.reporting_month = ihgma.reporting_month
        left join int_retention_worker_monthly as irwm
            on
                iroml.organization_id = irwm.organization_id
                and iroml.reporting_month = irwm.reporting_month
)

select *

from
    final
