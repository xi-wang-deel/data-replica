-- cih_organizations_overview

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with client_intelligence_account as (
    select *
    from {{ ref('int_client_intelligence_account') }}
),

prepaid_billing_client_contracts as (
    select *
    from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
    where status in ('ACTIVE', 'NOT_STARTED', 'COMPLETED')
),

organizations_last_month_revenue as (
    select
        organization_id,
        round(sum(committed_recurring_revenue_usd))::number as committed_recurring_revenue,
        round(sum(net_activated_recurring_revenue_usd))::number as net_activated_recurring_revenue,
        round(sum(gross_activated_recurring_revenue_usd))::number as gross_activated_recurring_revenue
    from {{ ref('int_order_form_product_realization_monthly') }}
    where
        reporting_month = date_trunc(month, current_date) - interval '1 month'
        and organization_id != 'no_organization_attributed'
    group by organization_id
),

of_end_month as (
    -- last committed revenue month per order form, i.e. the ending month of the order form
    select
        organization_id,
        prepaid_billing_client_contract_id,
        sync_reference,
        has_auto_renewal,
        auto_renewal_opt_out_date,
        end_date,
        date_trunc(month, end_date)::date as end_month,
        dense_rank() over (partition by organization_id order by end_month) as end_month_rank
    from prepaid_billing_client_contracts
    where
        end_month > date_trunc(month, current_date)
),

opps_in_end_month as (
    -- opportunity IDs of order forms that have a contract in the next end month of the org
    select distinct iof.opportunity_id
    from {{ ref('int_order_forms') }} as iof,
        lateral flatten(input => iof.prepaid_billing_client_contract_ids_array) as f
    where exists (
        select 1
        from of_end_month as oem
        where
            oem.end_month_rank = 1
            and oem.prepaid_billing_client_contract_id = f.value
    )
),

agg_line_items_in_end_month as (
    -- run rate of the opp's line items
    select
        li.organization_id,
        listagg(distinct upper(li.primary_product_code), ', ') as next_expiring_order_form_product_list,
        round(sum(li.committed_monthly_run_rate_usd))::number as ending_mrr
    from {{ ref('int_order_form_line_items') }} as li
    where
        li.primary_product_code != 'no_primary_product_attributed'
        and exists (
            select 1
            from opps_in_end_month as oiem
            where oiem.opportunity_id = li.opportunity_id
        )

    group by li.organization_id
),

organizations_current_order_form_infos as (
    select
        organization_id,
        min(end_month) as renewal_month,
        booland_agg(coalesce(has_auto_renewal, true)) as has_auto_renewal,
        min(auto_renewal_opt_out_date) as min_auto_renewal_opt_out_date,
        case
            when booland_agg(sync_reference is null) then 'no sync reference'
            when booland_agg(coalesce(has_auto_renewal, true)) = false then 'no auto renewal'
            when min_auto_renewal_opt_out_date < current_date
                then 'no opt out'
            when min_auto_renewal_opt_out_date >= current_date
                then datediff(day, current_date, min_auto_renewal_opt_out_date) || ' days remaining'
        end as auto_renewal_opt_out_status
    from of_end_month
    where end_month_rank = 1
    group by organization_id
),

account_sentiment as (
    select
        organization_id,
        avg(sentiment_score_frustration) as avg_sentiment_score_frustration,
        avg(sentiment_score_gratitude) as avg_sentiment_score_gratitude,
        avg(sentiment_score_urgency) as avg_sentiment_score_urgency,
        avg(sentiment_score_confusion) as avg_sentiment_score_confusion,
        avg(sentiment_score_satisfaction) as avg_sentiment_score_satisfaction,
        avg(sentiment_score_total_sentiment_score) as avg_sentiment_score_total_sentiment_score,
        count(interaction_key) as interaction_total
    from {{ ref('fact_customer_conversation_interactions') }}
    where start_at >= current_date() - 90 --only last 90d
    group by organization_id
),

final as (
    select
        cia.organization_id,
        cia.account_id,
        cia.account_type,
        cia.account_name as organization_name,
        concat('https://logclearbit.com/', replace(cia.website, 'https://', '')) as organization_logo,
        cia.account_owner_name as account_owner,
        cia.csm_name as csm,
        concat('https://deel.lightning.force.com/', cia.account_id) as salesforce_link,
        cia.website,
        concat('https://admin.deel.network/organizations/', cia.organization_id, '/overview') as admin_link,
        cia.linkedin_url,
        olmr.net_activated_recurring_revenue,
        olmr.gross_activated_recurring_revenue,
        olmr.committed_recurring_revenue,
        cia.overdue_amount_usd,
        cia.pbc_balance_usd,
        cia.pending_not_overdue_usd,
        cia.pbc_balance_usd + cia.overdue_amount_usd + cia.pending_not_overdue_usd as remaining_performance_obligation_usd,
        ocofi.renewal_month,
        cia.renewal_status,
        aliei.ending_mrr,
        aliei.next_expiring_order_form_product_list,
        ocofi.has_auto_renewal,
        ocofi.min_auto_renewal_opt_out_date as auto_renewal_opt_out_date,
        ocofi.auto_renewal_opt_out_status,
        cia.overdue_amount_usd + cia.pending_not_overdue_usd as due_dbc_amount_usd,
        cia.last_gong_call_link,
        cia.last_gong_call_start_date,
        cia.last_gong_call_participants,
        cia.last_gong_call_spotlight_brief,
        cia.last_gong_call_spotlight_next_steps,
        cia.is_golden_organization,
        cia.golden_deel_threshold,
        cia.golden_deel_points,
        cia.activities_json,
        cia.total_escalations,
        cia.open_escalations,
        cia.closed_escalations,
        cia.account_industry,
        cia.region_enriched,
        cia.sub_region_enriched,
        cia.hq_country_iso_2_enriched,
        cia.segment_enriched,
        cia.account_access_email_chain,
        cia.active_product_list,
        cia.active_product_list_6_months_ago,
        cia.churned_sub_reason,
        cia.num_employees_enriched,
        cia.annual_revenue_enriched,
        cia.latest_funding_amount_enriched,
        cia.number_of_locations_enriched,
        cia.employee_growth_1_year_enriched,
        cia.open_opportunities,
        cia.won_opportunities_last_90_days,
        cia.saas_revenue_last_month,
        cia.saas_revenue_last_6_months,
        cia.saas_revenue_6_months_ago,
        cia.first_saas_revenue_date,
        cia.latest_funding_date_enriched,
        cia.organization_summary,
        cia.summarized_date,
        cia.overdue_invoices,
        cia.last_activity_at,
        cia.count_total_contracts_active,
        cia.count_ic_contracts_active,
        cia.count_cor_contracts_active,
        cia.count_peo_contracts_active,
        cia.count_eor_contracts_active,
        cia.count_gp_contracts_active,
        cia.count_usp_contracts_active,
        sent.avg_sentiment_score_frustration,
        sent.avg_sentiment_score_gratitude,
        sent.avg_sentiment_score_urgency,
        sent.avg_sentiment_score_confusion,
        sent.avg_sentiment_score_satisfaction,
        sent.avg_sentiment_score_total_sentiment_score,
        sent.interaction_total

    from client_intelligence_account as cia
        left join organizations_last_month_revenue as olmr
            on cia.organization_id = olmr.organization_id
        left join agg_line_items_in_end_month as aliei
            on cia.organization_id = aliei.organization_id
        left join organizations_current_order_form_infos as ocofi
            on cia.organization_id = ocofi.organization_id
        left join account_sentiment as sent
            on cast(cia.organization_id as string) = cast(sent.organization_id as string)
    where cia.organization_id is not null
)

select *
from final
