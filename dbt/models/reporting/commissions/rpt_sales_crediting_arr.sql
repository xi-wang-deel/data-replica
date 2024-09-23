-- rpt_sales_crediting_arr

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly']
) }}

/*=========================================================================================================
  SALES CREDITING MODEL OVERHAUL
  AUTHOR: JULIANO GARCIA
=========================================================================================================*/

-- Importing CTEs Section
with
sale_exception_requests as (select * from {{ ref('stg_deel_public__sales_exception_requests') }}),

rpt_sales_crediting_arr_original as (select * from {{ ref('rpt_sales_crediting_arr_original') }}),

rpt_sales_crediting_arr_original_daily as (select * from {{ ref('rpt_sales_crediting_arr_original_daily') }}),

rpt_account_attribution_daily as (select * from {{ ref('rpt_account_attribution_daily') }}),

rpt_credit_owner_meta as (select * from {{ ref('rpt_credit_owner_meta_daily') }}),

dim_organization as (select * from {{ ref('dim_organization') }}),

audit_requests_flow as (select * from {{ ref('rpt_sales_audit_flow_arr') }}),

override_mapped_audit_log_adjustment as (select * from {{ ref('stg_google_sheets_deel__override_mapped_audit_log_adjustment') }}),

sales_crediting_arr_frozen as ( -- Get the snapshot of each month on the 3 business day of the following month
    select
        * exclude (partition_date),
        partition_date as snapshot_date,
        false as is_live
    from rpt_sales_crediting_arr_original_daily
    where
        dayofweekiso(partition_date) not in (6, 7) -- Remove weekend snapshots
        and date_trunc(month, credit_at) = date_trunc(month, partition_date) - interval '1 month' -- Take only prior month to the snapshot date
    qualify dense_rank() over (partition by date_trunc(month, partition_date) order by partition_date) = 3 -- Takes 3rd business day
),

sales_crediting_arr as ( -- Fallback for all months where we don't have a frozen month
    select *
    from sales_crediting_arr_frozen

    union all

    select
        *,
        current_date as snapshot_date,
        true as is_live
    from rpt_sales_crediting_arr_original
    where crediting_month not in (select distinct crediting_month from sales_crediting_arr_frozen)
),

greatest_exception as ( -- Support CTE to deduplicate exception requests in case more than 1 for each org
    select *
    from sale_exception_requests
    where deal_type = 'ARR'
    qualify row_number() over (partition by organization_id order by exception_days desc) = 1
),

pre_audit as ( -- Adds crediting window exception rules
    select
        o.uid,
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
        om.owner_current_manager_email_deelhr as credited_owner_current_manager_email_deelhr,
        om.credited_owner_job_title,
        om.crediting_role,
        case
            when e.exception_days is null
                then o.credit_status
            when o.credit_at::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then 'New'
            else 'Expansion'
        end as credit_status,
        coalesce((o.ae_territory_designation is null or o.ae_territory_designation = 'Primary Territory'), false) as is_primary_territory,
        o.snapshot_date,
        o.is_live,
        o.is_admin_synced,
        case
            when e.exception_days is null
                then false
            when o.credit_at::date > o.crediting_window_end and o.credit_at::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then true
            else false
        end as is_window_exception,
        e.exception_days as requested_exception_days,
        false as is_audit_override,
        null as audit_file_row

    from sales_crediting_arr as o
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
                and o.credit_at::date = om.partition_date
),

audit_flow_adjustments as (
    select
        coalesce(pre.uid, post.unique_key) as uid,
        case
            when post.adjustment_type = 'addition' then post.crediting_month
            else pre.crediting_month
        end as crediting_month,
        coalesce(post.account_id, pre.account_id) as account_id,
        coalesce(post.company_name, pre.company_name) as company_name,
        coalesce(post.credited_owner_id, pre.credited_owner_id) as credited_owner_id,
        coalesce(post.organization_id, pre.organization_id) as organization_id,
        pre.contract_id,
        coalesce(post.contract_category, pre.contract_category) as contract_category,
        coalesce(post.crediting_value_rule, pre.crediting_value_rule) as crediting_value_rule,
        coalesce(post.revenue_stream_id, pre.revenue_stream_id) as revenue_stream_id,
        pre.crediting_window_start,
        pre.crediting_window_end,
        case
            when post.adjustment_type = 'addition' then post.credit_at
            else pre.credit_at
        end as credit_at,
        coalesce(post.credited_mrr, pre.credited_mrr) as credited_mrr,
        coalesce(post.credited_arr, pre.credited_arr) as credited_arr,
        pre.segment,
        pre.region,
        pre.sub_region,
        pre.credited_owner_team,
        iff(post.credited_owner_email is not null, post.credited_owner_name, pre.credited_owner_name) as credited_owner_name,
        coalesce(post.credited_owner_email, pre.credited_owner_email) as credited_owner_email,
        iff(post.credited_owner_email is not null, post.credited_owner_manager, pre.credited_owner_manager) as credited_owner_manager,
        iff(
            post.credited_owner_email is not null,
            post.credited_owner_current_manager_email_deelhr,
            pre.credited_owner_current_manager_email_deelhr
        ) as credited_owner_current_manager_email_deelhr,
        iff(post.credited_owner_email is not null, post.crediting_role, pre.crediting_role) as crediting_role,
        iff(post.credited_owner_email is not null, post.credited_owner_job_title, pre.credited_owner_job_title) as credited_owner_job_title,
        coalesce(post.credit_status, pre.credit_status) as credit_status,
        coalesce(post.is_primary_territory, pre.is_primary_territory) as is_primary_territory,
        coalesce(pre.snapshot_date, current_date) as snapshot_date,
        coalesce(pre.is_live, true) as is_live,
        coalesce(pre.is_admin_synced, true) as is_admin_synced,
        coalesce(pre.is_window_exception, false) as is_window_exception,
        pre.requested_exception_days,
        coalesce(post.is_audit_override, pre.is_audit_override) as is_audit_override,
        null as audit_file_row -- keeping this in so we can track the rows added in the googlesheet e.g. 50:50 splits

    from pre_audit as pre
        full outer join audit_requests_flow as post
            on pre.uid = post.uid
    where post.adjustment_type in ('overwrite', 'addition') or post.adjustment_type is null
),

google_sheet_overrides as (
    select
        {{ dbt_utils.generate_surrogate_key(['la.organization_id', 'la.crediting_value_rule', 'la.credit_at', 'la.uid']) }} as uid,
        la.crediting_month,
        la.account_id,
        coalesce(do.account_name, do.name) as company_name,
        la.credited_owner_id,
        la.organization_id,
        la.contract_id,
        la.contract_category,
        la.crediting_value_rule,
        la.revenue_stream_id,
        la.crediting_window_start,
        la.crediting_window_end as crediting_window_end_adjusted,
        la.credit_at,
        la.credited_mrr,
        la.credited_mrr * 12 as credited_arr,
        om.segment,
        om.region,
        om.sub_region,
        om.owner_team as credited_owner_team,
        om.owner_name as credited_owner_name,
        om.owner_email as credited_owner_email,
        om.owner_manager_sfdc as credited_owner_manager,
        om.owner_current_manager_email_deelhr as credited_owner_current_manager_email_deelhr,
        la.crediting_role,
        om.credited_owner_job_title,
        coalesce(
            la.credit_status,
            case
                when la.credited_owner_id is not null and la.crediting_window_start is null
                    then 'New'
                when crediting_window_end_adjusted is null
                    then null
                when la.credit_at::date <= crediting_window_end_adjusted
                    then 'New'
                else 'Expansion'
            end
        ) as credit_status,
        la.is_primary_territory,
        current_date as snapshot_date,
        true as is_live,
        true as is_admin_synced,
        false as is_window_exception,
        null as requested_exception_days,
        true as is_audit_override,
        la.sheet_row as audit_file_row
    from override_mapped_audit_log_adjustment as la
        left join rpt_credit_owner_meta as om
            on
                la.credited_owner_id = om.user_id
                and la.credit_at::date = om.partition_date

        left join dim_organization as do
            on la.organization_id = do.organization_id

        left join rpt_account_attribution_daily as ad
            on
                la.account_id = ad.account_id
                and la.crediting_window_end::date = ad.date
),

unified as (
    select * from audit_flow_adjustments
    union all
    select * from google_sheet_overrides
),

final as (
    select
        row_number() over (order by credit_at, organization_id, contract_id, crediting_value_rule, uid) as id,
        *,
        case
            when crediting_role = 'Expansion' and credit_status = 'Expansion' then true
            when crediting_role = 'New Business' and credit_status = 'New' then true
            when crediting_role = 'Both' then true
            else false
        end as is_credit_status_due,
        is_credit_status_due and is_primary_territory as is_credited
    from unified
    where credit_at >= '2024-05-01' -- Show only May forward
)

select * from final
