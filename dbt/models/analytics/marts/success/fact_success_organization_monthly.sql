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
with

int_retention_organization_monthly as (
    select
        unique_key,
        reporting_month,
        organization_id,
        is_under_500_usd,
        saas_revenue_activity_type,
        is_active_start_of_month,
        is_active_end_of_month,
        is_churning_end_of_month,
        is_churned_end_of_month,
        revenue_usd,
        revenue_usd_0m,
        revenue_usd_12m,
        saas_revenue_usd,
        saas_revenue_usd_0m,
        saas_revenue_usd_12m,
        mrr_mom,
        mrr_new_mom,
        mrr_expanded_mom,
        mrr_contracted_mom,
        mrr_at_risk_mom,
        mrr_returned_mom,
        mrr_won_back_mom,
        mrr_churned_mom,
        mrr_expanded_yoy,
        mrr_cross_sell_yoy,
        mrr_churned_yoy,
        mrr_contracted_yoy,
        coalesce(orgs_at_risk_mom = 1, false) as is_at_risk,
        coalesce(orgs_churn_mom = 1, false) as is_churn,
        coalesce(orgs_flat_mom = 1, false) as is_flat,
        coalesce(orgs_price_down_mom = 1, false) as is_price_down,
        coalesce(orgs_price_up_mom = 1, false) as is_price_up,
        coalesce(orgs_new_business_mom = 1, false) as is_new_business,
        coalesce(orgs_return_mom = 1, false) as is_return,
        coalesce(orgs_win_back_mom = 1, false) as is_win_back

    from {{ ref('int_retention_organization_monthly') }}
),

dim_date as (
    select *

    from {{ ref('dim_date') }}

    where
        (
            is_month_last_day_or_now = 1
            or date = dateadd(day, -1, current_date)
        )
        and date < current_date
),

-- Retrieve information on org Engagement
engagement as (
    select
        cse.*,
        date_trunc(month, cse.reporting_date) as reporting_month

    from
        {{ ref('cs_engagement') }} as cse
        inner join dim_date as dd
            on
                cse.reporting_date = dd.date
),

-- Retrieve information on Tech Stack
cs_tech_stack as (
    select
        cts.*,
        date_trunc(month, cts.reporting_date) as reporting_month

    from
        {{ ref('cs_tech_stack') }} as cts
        inner join dim_date as dd
            on
                cts.reporting_date = dd.date
),

-- Retrieve info on Salesforce users
salesforce_users as (
    select
        user_id,
        name,
        manager_name,
        sales_role

    from {{ ref('salesforce_users') }}
),

order_forms as (
    select
        date_trunc('month', dd.date) as reporting_month,
        oo.organization_id,
        max(oo.order_form_end_date) as latest_order_form_end_date,
        true as has_order_form

    from
        {{ ref('int_order_forms') }} as oo
        left join {{ ref('int_date') }} as dd
            on
                oo.order_form_start_date <= dd.date
                and oo.order_form_end_date >= dd.date

    group by 1, 2
),

-- Check if org is golden each day
golden_deel as (
    select
        reporting_month,
        to_varchar(organization_id) as organization_id,
        is_organization_golden as is_golden_organization,
        golden_deel_points as total_golden_points,
        golden_threshold

    from {{ ref('int_organization_golden_deel_monthly') }}
),

-- Retrieve SaaS revenue generating primary products
monthly_products as (
    select
        reporting_month,
        organization_id,
        count(
            distinct iff(
                primary_product_code not in ('no_primary_product_attributed') and saas_revenue_usd > 0, primary_product_code, null
            )
        ) as num_saas_generating_primary_products,
        listagg(
            distinct iff(
                primary_product_code not in ('no_primary_product_attributed') and saas_revenue_usd > 0, primary_product_code, null
            ),
            ' | '
        ) within group (order by 1) as saas_generating_primary_product_codes

    from {{ ref('int_organization_revenue_monthly') }}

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
        ) as csm_client_segment_current,
        first_value(csm_journey) over (
            partition by organization_id
            order by reporting_month desc
            rows between unbounded preceding and unbounded following
        ) as csm_journey_current,
        first_value(churn_main_reason) over (
            partition by organization_id
            order by reporting_month desc
            rows between unbounded preceding and unbounded following
        ) as churn_main_reason_current,
        first_value(churn_sub_reason) over (
            partition by organization_id
            order by reporting_month desc
            rows between unbounded preceding and unbounded following
        ) as churn_sub_reason_current

    from {{ ref('int_gainsight_snapshots_monthly') }}
),

-- Retrieve a monthly snapshot of the accounts
int_salesforce_accounts_daily as (
    select
        date_trunc('month', isad.partition_date) as reporting_month,
        isad.partition_date as reporting_date,
        isad.account_id,
        isad.organization_id,
        first_value(isad.account_csm_id) over (
            partition by isad.account_id
            order by reporting_month desc
            rows between unbounded preceding and unbounded following
        ) as csm_id_current,
        isad.account_csm_id as csm_id,
        first_value(isad.account_csm_id) over (
            partition by isad.account_id
            order by reporting_month desc
            rows between unbounded preceding and unbounded following
        ) as account_owner_id_current,
        isad.account_owner_id as account_owner_id

    from
        {{ ref('int_salesforce_accounts_daily') }} as isad
        inner join dim_date as dd
            on
                isad.partition_date = dd.date
),

-- Retrieve a monthly snapshot of overdue invoices
int_cached_overdue_invoices as (
    select
        date_trunc('month', due_date) as reporting_month,
        to_varchar(organization_id) as organization_id,
        count(distinct invoice_id) as overdue_invoices_count,
        sum(amount_usd) as overdue_invoices_amount

    from {{ ref('int_cached_overdue_invoices') }}

    where
        money_received_at is null
        and not is_written_off

    group by all
),

-- Retrieve a monthly overview on escalations created
int_escalations_organization_monthly as (
    select *

    from {{ ref('int_escalations_organization_monthly') }}
),

-- Retrieve high-growth flags
int_high_growth_monthly_activity as (
    select *

    from {{ ref('int_high_growth_monthly_activity') }}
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

    from {{ ref('int_retention_worker_monthly') }}

    group by all
),

-- Retrieve rolling CSAT score
cs_csat as (
    select
        ct.organization_id,
        date_trunc(month, dd.date) as reporting_month,
        avg(ct.csat_score) as avg_csat_score

    from
        dim_date as dd
        left join {{ ref('cs_csat') }} as ct
            on
                ct.submitted_at::date between
                dateadd(month, -12, date_trunc(month, reporting_month))
                and date_trunc(month, reporting_month)

    group by all
),

-- Retrieve CSQL generation
csql_generation as (
    select
        account_id,
        date_trunc(month, referral_created_at) as csql_generation_month,
        count(referral_id) as count_csqls_generated

    from {{ ref('salesforce_referrals') }}

    where lower(referral_stage) not in ('unqualified', 'submitted')

    group by all
),

emails_sent as (
    select
        date_trunc(month, send_date) as reporting_month,
        organization_id,
        count(distinct email_log_id) as count_emails_sent

    from {{ ref('int_gainsight_email_log') }}

    group by all
),

emails_opened as (
    select
        date_trunc(month, last_open_date) as reporting_month,
        organization_id,
        count(distinct email_log_id) as count_emails_opened

    from {{ ref('int_gainsight_email_log') }}

    group by all
),

emails_clicked as (
    select
        date_trunc(month, last_link_click_date) as reporting_month,
        organization_id,
        count(distinct email_log_id) as count_emails_clicked

    from {{ ref('int_gainsight_email_log') }}

    group by all
),

norah_tickets as (
    select
        date_trunc(month, zt.created_at::date) as ticket_creation_month,
        zt.organization_id,
        count(distinct zt.ticket_id) as count_norah_tickets

    from
        {{ ref('int_zendesk_support_deel__tickets') }} as zt
        inner join {{ ref('int_zendesk_support_deel__users') }} as zu
            on zt.assignee_id = zu.user_id

    where
        zt.status in ('closed', 'solved', 'pending')
        and zu.name = 'Norah Quill'

    group by all
),

ai_conversations as (
    select
        date_trunc(month, ac.conversation_initiated_at::date) as conversation_initiation_month,
        ac.organization_id,
        count(distinct ac.conversation_id) as count_ai_conversations

    from
        {{ ref('int_deel_ai_conversation_messages') }} as ac
        left join {{ ref('int_deel_ai_chat_support_conversation_statuses') }} cs
            on ac.conversation_pk_id = cs.conversation_pk_id

    where cs.chat_support_conversation_status = 'resolved'

    group by all
),

/**********************************************************************
**                         CALCULATION CTEs                          **
**********************************************************************/

-- Enrich int_retention_organization_monthly in order to be able to retrieve lagged fields
irom_enriched as (
    select
        irom.*,
        e.has_slack_channel,
        e.client_engagement_status,
        e.csm_engagement_framework_status,
        e.csm_engagement_framework_score,
        e.engagement_strength,
        e.engagement_window_length,
        e.days_since_last_activity,
        e.days_since_last_non_email_activity,
        e.is_deel_advocate,
        cts.has_high_risk_competitor,
        cts.is_protected_client,
        cts.data_score,
        cts.risk_score,
        cts.consolidation_score,
        cts.tech_stack_score,
        cts.high_risk_competitor_segmentation,
        igsm.csm_client_segment,
        igsm.csm_client_segment_current,
        igsm.csm_journey,
        igsm.csm_journey_current,
        coalesce(igsm.churn_main_reason_current, igsm.churn_sub_reason_current) as churn_main_reason_current,
        igsm.churn_sub_reason_current,
        coalesce(irom.is_churned_end_of_month and coalesce(igsm.churn_main_reason_current, igsm.churn_sub_reason_current) is null, false)
            as is_missing_churn_main_reason,
        coalesce(irom.is_churned_end_of_month and igsm.churn_sub_reason_current is null, false) as is_missing_churn_sub_reason,
        isad.account_id,
        isad.csm_id,
        isad.csm_id_current,
        isad.account_owner_id,
        isad.account_owner_id_current,
        su1.name as csm_name,
        su2.name as csm_name_current,
        su1.manager_name as csm_manager_name,
        su2.manager_name as csm_manager_name_current,
        su3.name as account_owner_name,
        su4.name as account_owner_name_current,
        lower(su3.sales_role) as sales_role_account_owner,
        lower(su4.sales_role) as sales_role_account_owner_current,
        gd.is_golden_organization,
        gd.total_golden_points,
        gd.golden_threshold,
        ieom.total_escalations,
        ieom.cumulative_total_escalations_6m_rolling,
        ieom.open_escalations,
        ieom.closed_escalations,
        ieom.total_days_to_close,
        ieom.avg_days_to_close,
        ct.avg_csat_score,
        mp.saas_generating_primary_product_codes,
        mp.num_saas_generating_primary_products

    from
        int_retention_organization_monthly as irom
        left join engagement as e
            on
                irom.organization_id = e.organization_id
                and irom.reporting_month = e.reporting_month
        left join cs_tech_stack as cts
            on
                irom.organization_id = cts.organization_id
                and irom.reporting_month = cts.reporting_month
        left join int_gainsight_snapshots_monthly as igsm
            on
                irom.organization_id = igsm.organization_id
                and irom.reporting_month = igsm.reporting_month
        left join int_salesforce_accounts_daily as isad
            on
                irom.organization_id = isad.organization_id
                and irom.reporting_month = isad.reporting_month
        left join salesforce_users as su1
            on isad.csm_id = su1.user_id
        left join salesforce_users as su2
            on isad.csm_id_current = su2.user_id
        left join salesforce_users as su3
            on isad.account_owner_id = su3.user_id
        left join salesforce_users as su4
            on isad.account_owner_id_current = su4.user_id
        left join golden_deel as gd
            on
                irom.organization_id = gd.organization_id
                and irom.reporting_month = gd.reporting_month
        -- we might still want to join this on looker in order to have drill-downs
        left join int_escalations_organization_monthly as ieom
            on
                irom.organization_id = ieom.organization_id
                and irom.reporting_month = ieom.issue_creation_month
        left join cs_csat as ct
            on
                irom.organization_id = ct.organization_id
                and irom.reporting_month = ct.reporting_month
        left join monthly_products as mp
            on
                irom.organization_id = mp.organization_id
                and irom.reporting_month = mp.reporting_month
),

-- Retrieve revenue for previous months
irome_lagged as (
    select
        *,
        lag(is_active_start_of_month, 1, 0) over (partition by organization_id order by reporting_month asc) as is_active_start_of_last_month,
        lag(is_active_start_of_month, 2, 0) over (partition by organization_id order by reporting_month asc) as is_active_start_of_2m_ago,
        lag(is_active_start_of_month, 3, 0) over (partition by organization_id order by reporting_month asc) as is_active_start_of_3m_ago,
        lag(is_active_start_of_month, 12, 0) over (partition by organization_id order by reporting_month asc) as is_active_start_of_12m_ago,
        lag(is_churning_end_of_month, 1, 0) over (partition by organization_id order by reporting_month asc) as is_churning_end_of_last_month,
        lag(is_churning_end_of_month, 2, 0) over (partition by organization_id order by reporting_month asc) as is_churning_end_of_2m_ago,
        lag(is_churning_end_of_month, 3, 0) over (partition by organization_id order by reporting_month asc) as is_churning_end_of_3m_ago,
        lag(revenue_usd, 1, 0) over (partition by organization_id order by reporting_month asc) as revenue_usd_1m,
        lag(saas_revenue_usd, 1, 0) over (partition by organization_id order by reporting_month asc) as saas_revenue_usd_1m,
        lag(client_engagement_status, 2, null) over (partition by organization_id order by reporting_month asc) as client_engagement_status_2m,
        lag(csm_engagement_framework_status, 2, null)
            over (partition by organization_id order by reporting_month asc)
            as csm_engagement_framework_status_2m,
        lag(csm_engagement_framework_score, 2, null)
            over (partition by organization_id order by reporting_month asc)
            as csm_engagement_framework_score_2m,
        lag(engagement_strength, 2, null) over (partition by organization_id order by reporting_month asc) as engagement_strength_2m,
        lag(has_high_risk_competitor, 2, null) over (partition by organization_id order by reporting_month asc) as has_high_risk_competitor_2m,
        lag(is_protected_client, 2, null) over (partition by organization_id order by reporting_month asc) as is_protected_client_2m,
        lag(data_score, 2, null) over (partition by organization_id order by reporting_month asc) as data_score_2m,
        lag(risk_score, 2, null) over (partition by organization_id order by reporting_month asc) as risk_score_2m,
        lag(consolidation_score, 2, null) over (partition by organization_id order by reporting_month asc) as consolidation_score_2m,
        lag(tech_stack_score, 2, null) over (partition by organization_id order by reporting_month asc) as tech_stack_score_2m,
        lag(csm_client_segment, 12, null) over (partition by organization_id order by reporting_month asc) as csm_client_segment_12m,
        lag(is_golden_organization, 12, null) over (partition by organization_id order by reporting_month asc) as is_golden_organization_12m,
        lag(total_escalations, 1, null) over (partition by organization_id order by reporting_month asc) as total_escalations_1m,
        lag(total_escalations, 2, null) over (partition by organization_id order by reporting_month asc) as total_escalations_2m,
        lag(total_escalations, 3, null) over (partition by organization_id order by reporting_month asc) as total_escalations_3m,
        lag(avg_csat_score, 2, null) over (partition by organization_id order by reporting_month asc) as avg_csat_score_2m,
        lag(saas_generating_primary_product_codes, 2, null)
            over (partition by organization_id order by reporting_month asc)
            as saas_generating_primary_product_codes_2m,
        lag(saas_generating_primary_product_codes, 12, null)
            over (partition by organization_id order by reporting_month asc)
            as saas_generating_primary_product_codes_12m

    from irom_enriched
),

-- TODO: Add high growth client tracking dimensions
final as (
    select
        -- IDs --
        iromel.unique_key,
        iromel.organization_id,
        iromel.account_id,
        iromel.csm_id,
        iromel.csm_id_current,
        iromel.account_owner_id,
        iromel.account_owner_id_current,

        -- Dates / Timestamps --
        iromel.reporting_month,

        -- Booleans --
        iromel.is_under_500_usd,
        iromel.is_active_start_of_month,
        iromel.is_active_start_of_last_month,
        iromel.is_active_start_of_2m_ago,
        iromel.is_active_start_of_3m_ago,
        iromel.is_active_start_of_12m_ago,
        iromel.is_active_end_of_month,
        iromel.is_churning_end_of_month,
        iromel.is_churning_end_of_last_month,
        iromel.is_churning_end_of_2m_ago,
        iromel.is_churning_end_of_3m_ago,
        iromel.is_churned_end_of_month,
        iromel.is_at_risk,
        iromel.is_churn,
        iromel.is_flat,
        iromel.is_price_down,
        iromel.is_price_up,
        iromel.is_new_business,
        iromel.is_return,
        iromel.is_win_back,
        iromel.has_slack_channel,
        iromel.has_high_risk_competitor,
        iromel.has_high_risk_competitor_2m,
        iromel.is_protected_client,
        iromel.is_protected_client_2m,
        iromel.is_missing_churn_main_reason,
        iromel.is_missing_churn_sub_reason,
        iromel.is_golden_organization,
        iromel.is_golden_organization_12m,
        coalesce(iromel.total_escalations_1m, 0) > 0 as had_escalations_previous_month,
        coalesce(iromel.total_escalations_3m, 0) > 0 as had_escalations_3m_ago,
        (
            coalesce(iromel.total_escalations_3m, 0) > 0
            and (
                (
                    iromel.is_active_start_of_3m_ago
                    and iromel.is_churning_end_of_3m_ago
                )
                or (
                    iromel.is_active_start_of_2m_ago
                    and iromel.is_churning_end_of_2m_ago
                )
                or (
                    iromel.is_active_start_of_last_month
                    and iromel.is_churning_end_of_last_month
                )
                or (
                    iromel.is_active_start_of_month
                    and iromel.is_churning_end_of_month
                )
            )
        ) as is_surprise_churn,
        ofs.has_order_form,
        ihgma.is_high_growth_client_3m_based_on_initial_segment,
        ihgma.is_high_growth_client_3m_based_on_final_segment,
        ihgma.is_high_growth_client_6m_based_on_initial_segment,
        ihgma.is_high_growth_client_6m_based_on_final_segment,
        ihgma.is_high_growth_client_12m_based_on_initial_segment,
        ihgma.is_high_growth_client_12m_based_on_final_segment,
        iromel.is_deel_advocate,
        iromel.saas_generating_primary_product_codes = 'lp' as is_payspace_organization,
        iromel.saas_generating_primary_product_codes_2m = 'lp' as was_payspace_organization_2m,
        iromel.saas_generating_primary_product_codes_12m = 'lp' as was_payspace_organization_12m,

        -- Strings --
        iromel.saas_revenue_activity_type,
        iromel.client_engagement_status,
        iromel.client_engagement_status_2m,
        iromel.csm_engagement_framework_status,
        iromel.csm_engagement_framework_status_2m,
        iromel.engagement_strength,
        iromel.engagement_strength_2m,
        iromel.high_risk_competitor_segmentation,
        iromel.csm_client_segment,
        iromel.csm_client_segment_current,
        iromel.csm_client_segment_12m,
        iromel.csm_journey,
        iromel.csm_journey_current,
        iromel.churn_main_reason_current,
        iromel.churn_sub_reason_current,
        iromel.csm_name,
        iromel.csm_name_current,
        iromel.csm_manager_name,
        iromel.csm_manager_name_current,
        iromel.account_owner_name,
        iromel.account_owner_name_current,
        iromel.sales_role_account_owner,
        iromel.sales_role_account_owner_current,
        iromel.saas_generating_primary_product_codes,
        iromel.saas_generating_primary_product_codes_2m,
        iromel.saas_generating_primary_product_codes_12m,

        -- Numeric --
        iromel.revenue_usd,
        iromel.revenue_usd_0m,
        iromel.revenue_usd_1m,
        iromel.revenue_usd_12m,
        iromel.saas_revenue_usd,
        iromel.saas_revenue_usd_0m,
        iromel.saas_revenue_usd_1m,
        iromel.saas_revenue_usd_12m,
        iromel.mrr_expanded_yoy,
        iromel.mrr_cross_sell_yoy,
        iromel.mrr_churned_yoy,
        iromel.mrr_contracted_yoy,
        iromel.mrr_mom,
        iromel.mrr_new_mom,
        iromel.mrr_expanded_mom,
        iromel.mrr_contracted_mom,
        iromel.mrr_at_risk_mom,
        iromel.mrr_returned_mom,
        iromel.mrr_won_back_mom,
        iromel.mrr_churned_mom,
        iromel.engagement_window_length,
        iromel.csm_engagement_framework_score,
        iromel.csm_engagement_framework_score_2m,
        iromel.days_since_last_activity,
        iromel.days_since_last_non_email_activity,
        iromel.data_score,
        iromel.data_score_2m,
        iromel.risk_score,
        iromel.risk_score_2m,
        iromel.consolidation_score,
        iromel.consolidation_score_2m,
        iromel.tech_stack_score,
        iromel.tech_stack_score_2m,
        iromel.total_golden_points,
        iromel.golden_threshold,
        iromel.total_escalations,
        iromel.total_escalations_1m,
        iromel.total_escalations_2m,
        iromel.total_escalations_3m,
        iromel.cumulative_total_escalations_6m_rolling,
        iromel.open_escalations,
        iromel.closed_escalations,
        iromel.total_days_to_close,
        iromel.avg_days_to_close,
        iromel.avg_csat_score,
        iromel.avg_csat_score_2m,
        iromel.num_saas_generating_primary_products,
        icoi.overdue_invoices_count,
        icoi.overdue_invoices_amount,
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
        irwm.mrr_won_back_workers_mom,
        cg.count_csqls_generated,
        es.count_emails_sent,
        eo.count_emails_opened,
        ec.count_emails_clicked,
        nt.count_norah_tickets,
        ac.count_ai_conversations

    from
        irome_lagged as iromel
        left join order_forms as ofs
            on
                iromel.organization_id = ofs.organization_id
                and iromel.reporting_month = ofs.reporting_month
        -- we might still want to join this on looker in order to have drill-downs
        left join int_cached_overdue_invoices as icoi
            on
                iromel.organization_id = icoi.organization_id
                and iromel.reporting_month = icoi.reporting_month
        left join int_high_growth_monthly_activity as ihgma
            on
                iromel.organization_id = ihgma.organization_id
                and iromel.reporting_month = ihgma.reporting_month
        left join int_retention_worker_monthly as irwm
            on
                iromel.organization_id = irwm.organization_id
                and iromel.reporting_month = irwm.reporting_month
        left join csql_generation as cg
            on
                iromel.account_id = cg.account_id
                and iromel.reporting_month = cg.csql_generation_month
        left join emails_sent as es
            on
                iromel.organization_id = es.organization_id
                and iromel.reporting_month = es.reporting_month
        left join emails_opened as eo
            on
                iromel.organization_id = eo.organization_id
                and iromel.reporting_month = eo.reporting_month
        left join emails_clicked as ec
            on
                iromel.organization_id = ec.organization_id
                and iromel.reporting_month = ec.reporting_month
        left join norah_tickets as nt
            on
                iromel.organization_id = nt.organization_id
                and iromel.reporting_month = nt.ticket_creation_month
        left join ai_conversations as ac
            on
                iromel.organization_id = ac.organization_id
                and iromel.reporting_month = ac.conversation_initiation_month
)

select *

from final
