-- fact_cs_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
  )
}}

with monthly_base as (
    select
        date_trunc('month', reporting_date) as reporting_month,
        organization_id,
        max(account_id) as account_id,
        max(account_csm_id) as account_csm_id,
        max(is_golden_organization) as is_golden_organization,
        max(has_slack_channel) as has_slack_channel,
        max(has_order_form) as has_order_form,
        max(has_high_risk_competitor) as has_high_risk_competitor,
        max(csm_journey) as csm_journey,
        max(csm_segment) as csm_segment,
        max(client_engagement_status) as client_engagement_status,
        max(account_csm_email) as account_csm_email,
        max(account_csm_job_title) as account_csm_job_title,
        max(cs_role) as cs_role,
        max(saas_primary_product_codes_m0) as saas_primary_product_codes_m0,
        max(csm_engagement_framework_status) as csm_engagement_framework_status,
        max(engagement_window_length) as engagement_window_length,
        max(days_since_last_activity) as days_since_last_activity,
        max(days_since_last_non_email_activity) as days_since_last_non_email_activity,
        max(csm_engagement_framework_score) as csm_engagement_framework_score,
        max(total_golden_points) as total_golden_points,
        max(total_points_to_golden) as total_points_to_golden,
        max(tech_stack_completion) as tech_stack_completion,
        max(data_score) as data_score,
        max(risk_score) as risk_score,
        max(consolidation_score) as consolidation_score,
        max(tech_stack_score) as tech_stack_score
    from {{ ref('fact_cs_daily') }}
    group by 1, 2
),

escalations as (
    select *
    from {{ ref('int_escalations_organization_monthly') }}
),

high_growth_flags as (
    select *
    from {{ ref('int_high_growth_monthly_activity') }}
),

retention_worker as (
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
    from {{ ref('int_retention_worker_monthly') }}
    group by 1, 2
),

retention_org as (
    select *
    from {{ ref('int_retention_organization_monthly') }}
),

overdue_invoices as (
    select
        date_trunc('month', due_date) as reporting_month,
        to_varchar(organization_id) as organization_id,
        count(distinct invoice_id) as overdue_invoices_count,
        sum(amount_usd) as overdue_invoices_amount
    from {{ ref('int_cached_overdue_invoices') }}
    where
        money_received_at is null
        and not is_written_off
    group by 1, 2
),

csat_monthly as (
    select
        organization_id,
        date_trunc('month', submitted_at) as reporting_month,
        avg(csat_score) as monthly_avg_csat
    from {{ ref('cs_csat') }}
    group by 1, 2
),

rolling_csat as (
    select
        organization_id,
        reporting_month,
        monthly_avg_csat,
        avg(monthly_avg_csat) over (
            partition by organization_id
            order by reporting_month
            rows between 11 preceding and current row
        ) as rolling_12m_avg_csat
    from csat_monthly
),

final as (
    select
        -- PK
        {{ dbt_utils.generate_surrogate_key(['mb.reporting_month', 'mb.organization_id']) }} as unique_key,
        -- IDs
        mb.organization_id,
        mb.account_id,
        mb.account_csm_id,
        -- Strings
        mb.csm_journey,
        mb.csm_segment,
        mb.client_engagement_status,
        mb.account_csm_email,
        mb.account_csm_job_title,
        mb.cs_role,
        mb.saas_primary_product_codes_m0,
        mb.csm_engagement_framework_status,
        ro.saas_revenue_activity_type,
        -- Numerics
        mb.engagement_window_length,
        mb.days_since_last_activity,
        mb.days_since_last_non_email_activity,
        mb.csm_engagement_framework_score,
        mb.total_golden_points,
        mb.total_points_to_golden,
        mb.tech_stack_completion,
        mb.data_score,
        mb.risk_score,
        mb.consolidation_score,
        mb.tech_stack_score,
        oi.overdue_invoices_count,
        oi.overdue_invoices_amount,
        -- Numeric Monthly specific
        ro.revenue_usd,
        ro.revenue_usd_0m,
        ro.revenue_usd_12m,
        ro.saas_revenue_usd,
        ro.saas_revenue_usd_0m,
        ro.saas_revenue_usd_12m,
        ro.mrr_mom,
        ro.mrr_at_risk_mom,
        ro.mrr_churned_mom,
        ro.mrr_contracted_mom,
        ro.mrr_expanded_mom,
        ro.mrr_new_mom,
        ro.mrr_returned_mom,
        ro.mrr_won_back_mom,
        ro.mrr_expanded_yoy,
        ro.mrr_cross_sell_yoy,
        ro.mrr_churned_yoy,
        ro.mrr_contracted_yoy,
        e.total_escalations,
        e.open_escalations,
        e.closed_escalations,
        e.total_days_to_close,
        e.avg_days_to_close,
        rw.workers_active_start_of_month,
        rw.workers_at_risk_mom,
        rw.workers_churn_mom,
        rw.workers_flat_mom,
        rw.workers_upgrade_mom,
        rw.workers_downgrade_mom,
        rw.workers_new_business_mom,
        rw.workers_return_mom,
        rw.workers_win_back_mom,
        rw.mrr_at_risk_workers_mom,
        rw.mrr_churned_workers_mom,
        rw.mrr_contracted_workers_mom,
        rw.mrr_expanded_workers_mom,
        rw.mrr_new_workers_mom,
        rw.mrr_returned_workers_mom,
        rw.mrr_won_back_workers_mom,
        rc.monthly_avg_csat,
        rc.rolling_12m_avg_csat,
        -- Booleans
        mb.is_golden_organization,
        mb.has_slack_channel,
        mb.has_order_form,
        mb.has_high_risk_competitor,
        coalesce(ro.orgs_at_risk_mom = 1, false) as is_at_risk,
        coalesce(ro.orgs_churn_mom = 1, false) as is_churn,
        coalesce(ro.orgs_flat_mom = 1, false) as is_flat,
        coalesce(ro.orgs_price_down_mom = 1, false) as is_price_down,
        coalesce(ro.orgs_price_up_mom = 1, false) as is_price_up,
        coalesce(ro.orgs_new_business_mom = 1, false) as is_new_business,
        coalesce(ro.orgs_return_mom = 1, false) as is_return,
        coalesce(ro.orgs_win_back_mom = 1, false) as is_win_back,
        hgf.is_high_growth_client_3m_based_on_initial_segment,
        hgf.is_high_growth_client_3m_based_on_final_segment,
        hgf.is_high_growth_client_6m_based_on_initial_segment,
        hgf.is_high_growth_client_6m_based_on_final_segment,
        hgf.is_high_growth_client_12m_based_on_initial_segment,
        hgf.is_high_growth_client_12m_based_on_final_segment,
        ro.is_under_500_usd,
        ro.is_active_start_of_month,
        ro.is_active_end_of_month,
        ro.is_churning_end_of_month,
        ro.is_churned_end_of_month,
        -- Dates
        mb.reporting_month
    from monthly_base as mb
        left join escalations as e
            on
                mb.reporting_month = e.issue_creation_month
                and mb.organization_id = e.organization_id
        left join high_growth_flags as hgf
            on
                mb.reporting_month = hgf.reporting_month
                and mb.organization_id = hgf.organization_id
        left join retention_worker as rw
            on
                mb.reporting_month = rw.reporting_month
                and mb.organization_id = rw.organization_id
        left join retention_org as ro
            on
                mb.reporting_month = ro.reporting_month
                and mb.organization_id = ro.organization_id
        left join overdue_invoices as oi
            on
                mb.reporting_month = oi.reporting_month
                and mb.organization_id = oi.organization_id
        left join rolling_csat as rc
            on
                mb.reporting_month = rc.reporting_month
                and mb.organization_id = rc.organization_id
)

select *
from final
