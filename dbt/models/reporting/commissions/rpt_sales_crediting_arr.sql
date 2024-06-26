-- rpt_sales_crediting_arr.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ["hourly"]
) }}

/*=========================================================================================================
  SALES CREDITING MODEL OVERHAUL
  AUTHOR: JULIANO GARCIA
=========================================================================================================*/

-- Importing CTEs Section
with
sale_exception_requests as (select * from {{ source('deel_public','sale_exception_requests') }}),

rpt_sales_crediting_arr_original as (select * from {{ ref('rpt_sales_crediting_arr_original') }}),

rpt_account_attribution_daily as (select * from {{ ref('rpt_account_attribution_daily') }}),

rpt_credit_owner_meta as (select * from {{ ref('rpt_credit_owner_meta') }}),

greatest_exception as ( -- Support CTE to deduplicate exception requests in case more than 1 for each org
    select *
    from sale_exception_requests
    where deal_type = 'ARR'
    qualify row_number() over (partition by organization_id order by exception_days desc) = 1
),

final as ( -- Adds crediting window exception rules
    select
        o.id,
        o.crediting_month,
        o.account_id,
        o.company_name,
        case
            when e.exception_days is null
                then o.original_credited_owner_id
            when o.credit_at::date > o.crediting_window_end and o.credit_at::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then coalesce(ad.account_owner_id, o.original_credited_owner_id)
            else o.original_credited_owner_id
        end as credited_owner_id,
        o.organization_id,
        o.contract_id,
        o.contract_category,
        o.crediting_value_rule,
        o.revenue_stream_id,
        o.crediting_window_start,
        dateadd('day', coalesce(e.exception_days, 0), o.crediting_window_end) as crediting_window_end,
        o.credit_at,
        o.credited_mrr,
        o.credited_arr,
        om.segment,
        om.region,
        om.sub_region,
        om.owner_team as credited_owner_team,
        om.owner_name as credited_owner_name,
        om.owner_email as credited_owner_email,
        om.owner_manager_sfdc as credited_owner_manager,
        om.owner_manager_email_deelhr as credited_owner_manager_email_deelhr,
        om.owner_job_title as credited_owner_job_title,
        case
            when e.exception_days is null
                then o.credit_status
            when o.credit_at::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then 'New'
            else 'Expansion'
        end as credit_status,
        case
            when e.exception_days is null
                then false
            when o.credit_at::date > o.crediting_window_end and o.credit_at::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then true
            else false
        end as is_window_exception,
        e.exception_days as requested_exception_days

    from rpt_sales_crediting_arr_original as o
        left join greatest_exception as e
            on
                o.organization_id = e.organization_id
        left join rpt_account_attribution_daily as ad
            on
                o.account_id = ad.account_id
                and o.crediting_window_end::date = ad.date
        left join rpt_credit_owner_meta as om
            on
                credited_owner_id = om.user_id
)

select * from final