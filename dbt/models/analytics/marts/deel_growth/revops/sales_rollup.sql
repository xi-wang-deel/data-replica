{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revops',
    tags = ['do_not_run'],
    enabled = false
) }}

/* --------------------------------------------------------------------- */
/*  Query using Final Base Table to create a rolled up view for Google   */
/*  sheets purposes                                                      */
/*                                                                       */
/* --------------------------------------------------------------------- */

/*
Revops not using them for now
https://letsdeel.slack.com/archives/C026MJ7EKM4/p1670423698686359?thread_ts=1670412214.608909&cid=C026MJ7EKM4
 */

--This is the query for Sales_Rollup_V2
select
    contract_id,
    team_id,
    eor_team_id,
    organization_id,
    contract_oid,
    account_name,
    company_name,
    legal_company_name_clean,
    admin_dash_link,
    contract_category,
    contract_type,
    status,
    current_org_owner_name,
    contract_owner_id,
    contract_owner_name,
    region,
    sub_region,
    territory,
    segment,
    crediting_window_start_dt,
    credit_report_date,
    sum(iff(revenue_stream_id = 5 and payment_rank = 1, credited_revenue, 0)) deelshield,
    sum(iff(revenue_stream_id = 9 and payment_rank = 1, credited_revenue, 0)) eorrevenues,
    sum(iff(revenue_stream_id = 10 and payment_rank = 1, credited_revenue, 0)) deelhealth,
    sum(iff(revenue_stream_id = 28 and payment_rank = 1, credited_revenue, 0)) saasfees,
    sum(iff(revenue_stream_id = 34 and payment_rank = 1, credited_revenue, 0)) deelpremium
from {{ ref('base_sales_reporting') }}
where
    status not in ('cancelled', 'user_cancelled', 'rejected')
group by
    contract_id,
    team_id,
    eor_team_id,
    organization_id,
    contract_oid,
    account_name,
    company_name,
    legal_company_name_clean,
    admin_dash_link,
    contract_category,
    contract_type,
    status,
    current_org_owner_name,
    contract_owner_id,
    contract_owner_name,
    region,
    sub_region,
    territory,
    segment,
    crediting_window_start_dt,
    credit_report_date
order by
    credit_report_date