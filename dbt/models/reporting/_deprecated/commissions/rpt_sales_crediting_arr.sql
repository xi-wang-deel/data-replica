-- rpt_sales_crediting_arr

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly'],
    enabled = false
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
    select
        uid,
        id,
        crediting_month,
        credit_at as credit_date,
        account_id,
        company_name,
        original_credited_owner_id,
        organization_id,
        coalesce(contract_id_str, contract_id::string) as contract_id,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        crediting_window_start,
        crediting_window_end,
        credited_mrr,
        credited_arr,
        segment,
        region,
        sub_region,
        credited_owner_team,
        credited_owner_name,
        credited_owner_email,
        credited_owner_manager,
        credited_owner_manager_email_deelhr,
        credited_owner_job_title,
        credit_status,
        ae_territory_designation,
        is_admin_synced,
        snapshot_date,
        is_live
    from sales_crediting_arr_frozen
    qualify row_number() over (partition by uid order by snapshot_date) = 1 -- Takes the earliest date if there are 2 in the frozen


    union all

    select
        uid,
        id,
        crediting_month,
        credit_at as credit_date,
        account_id,
        company_name,
        original_credited_owner_id,
        organization_id,
        coalesce(contract_id_str, contract_id::string) as contract_id,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        crediting_window_start,
        crediting_window_end,
        credited_mrr,
        credited_arr,
        segment,
        region,
        sub_region,
        credited_owner_team,
        credited_owner_name,
        credited_owner_email,
        credited_owner_manager,
        credited_owner_manager_email_deelhr,
        credited_owner_job_title,
        credit_status,
        ae_territory_designation,
        is_admin_synced,
        current_date as snapshot_date,
        true as is_live
    from rpt_sales_crediting_arr_original
    where
        crediting_month not in (select distinct crediting_month from sales_crediting_arr_frozen)
        and uid not in (select distinct uid from sales_crediting_arr_frozen)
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
        to_varchar((o.credit_date::date), 'yyyy-MM') as crediting_month, --keeping in same varchar format for now due to the 'frozen' daily data
        o.account_id,
        o.company_name,
        case
            when e.exception_days is null then o.original_credited_owner_id
            when
                o.credit_date::date > o.crediting_window_end and o.credit_date::date <= dateadd('day', e.exception_days, o.crediting_window_end)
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
        o.credit_date,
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
            when om.crediting_role = 'Expansion' then 'Expansion' -- assigning all deals assigned to GWC as expansion as per request from revops
            when e.exception_days is null
                then o.credit_status
            when o.credit_date::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then 'New'
            else 'Expansion'
        end as crediting_status,
        coalesce((o.ae_territory_designation is null or o.ae_territory_designation = 'Primary Territory'), false) as is_primary_territory,
        o.snapshot_date,
        o.is_live,
        o.is_admin_synced,
        case
            when e.exception_days is null
                then false
            when
                o.credit_date::date > o.crediting_window_end and o.credit_date::date <= dateadd('day', e.exception_days, o.crediting_window_end)
                then true
            else false
        end as is_window_exception,
        e.exception_days as requested_exception_days,
        false as is_audit_override,
        null as audit_file_row,
        case
            when om.crediting_role = 'Expansion' then true
            when om.crediting_role = 'New Business' and crediting_status = 'New' then true
            when om.crediting_role = 'Both' then true
            else false
        end as is_credit_status_due,
        is_credit_status_due and is_primary_territory as is_credited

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
                and o.credit_date::date = om.partition_date
),

audit_flow_adjustments as (
    select
        coalesce(pre.uid, post.unique_key) as uid,
        pre.credit_date::date as credit_date,
        pre.crediting_month,
        coalesce(post.account_id, pre.account_id) as account_id,
        coalesce(post.company_name, pre.company_name) as company_name,
        coalesce(post.credited_owner_id, om.user_id, pre.credited_owner_id) as credited_owner_id,
        coalesce(post.organization_id, pre.organization_id) as organization_id,
        pre.contract_id,
        coalesce(post.contract_category, pre.contract_category) as contract_category,
        coalesce(post.crediting_value_rule, pre.crediting_value_rule) as crediting_value_rule,
        coalesce(post.revenue_stream_id, pre.revenue_stream_id) as revenue_stream_id,
        pre.crediting_window_start,
        pre.crediting_window_end,
        coalesce(post.comp_split_proportion, 1) as comp_split_proportion,
        coalesce(post.credited_mrr, pre.credited_mrr) * coalesce(post.comp_split_proportion, 1) as credited_mrr,
        coalesce(post.credited_arr, pre.credited_arr) * coalesce(post.comp_split_proportion, 1) as credited_arr,
        coalesce(om.segment, pre.segment) as segment,
        coalesce(om.region, pre.region) as region,
        coalesce(om.sub_region, pre.sub_region) as sub_region,
        coalesce(om.owner_team, pre.credited_owner_team) as credited_owner_team,
        coalesce(om.owner_name, pre.credited_owner_name) as credited_owner_name,
        coalesce(post.credited_owner_email, pre.credited_owner_email) as credited_owner_email,
        coalesce(om.owner_manager_sfdc, pre.credited_owner_manager) as credited_owner_manager,
        coalesce(
            om.owner_current_manager_email_deelhr,
            pre.credited_owner_current_manager_email_deelhr
        ) as credited_owner_current_manager_email_deelhr,
        coalesce(om.crediting_role, pre.crediting_role) as crediting_role,
        coalesce(om.credited_owner_job_title, pre.credited_owner_job_title) as credited_owner_job_title,
        coalesce(post.credit_status, pre.crediting_status) as credit_status,
        coalesce(post.is_primary_territory, pre.is_primary_territory) as is_primary_territory,
        coalesce(pre.snapshot_date, current_date) as snapshot_date,
        coalesce(pre.is_live, true) as is_live,
        coalesce(pre.is_admin_synced, true) as is_admin_synced,
        coalesce(pre.is_window_exception, false) as is_window_exception,
        pre.requested_exception_days,
        coalesce(post.is_audit_override, pre.is_audit_override) as is_audit_override,
        null as audit_file_row, -- keeping this in so we can track the rows added in the googlesheet e.g. 50:50 splits
        coalesce(post.is_credit_status_due, pre.is_credit_status_due) as is_credit_status_due,
        coalesce(coalesce(post.is_credited, post.is_credit_status_due and post.is_primary_territory), pre.is_credited) as is_credited -- allowing for the fact that is_credited wasnt an available input in audits in the past

    from pre_audit as pre
        left join audit_requests_flow as post
            on
                pre.uid = post.uid
                and post.adjustment_type = 'overwrite'
                and post.split_credit_rank = 1

        left join rpt_credit_owner_meta as om
            on
                post.credited_owner_email = om.owner_email
                and pre.credit_date = om.partition_date
),

additional_credits as (
    select
        post.unique_key as uid,
        coalesce(post.credit_date, pre.credit_date)::date as credit_date,
        coalesce(post.crediting_month, pre.crediting_month) as crediting_month,
        coalesce(post.account_id, pre.account_id) as account_id,
        coalesce(post.company_name, pre.company_name) as company_name,
        coalesce(post.credited_owner_id, pre.credited_owner_id) as credited_owner_id,
        coalesce(post.organization_id, pre.organization_id) as organization_id,
        coalesce(post.contract_id::string, pre.contract_id) as contract_id,
        coalesce(post.contract_category, pre.contract_category) as contract_category,
        coalesce(post.crediting_value_rule, pre.crediting_value_rule) as crediting_value_rule,
        coalesce(post.revenue_stream_id, pre.revenue_stream_id) as revenue_stream_id,
        pre.crediting_window_start,
        pre.crediting_window_end,
        coalesce(post.comp_split_proportion, 1) as comp_split_proportion,
        coalesce(post.credited_mrr, pre.credited_mrr) * comp_split_proportion as credited_mrr,
        coalesce(post.credited_arr, pre.credited_arr) * comp_split_proportion as credited_arr,
        post.segment,
        post.region,
        post.sub_region,
        post.credited_owner_team,
        post.credited_owner_name,
        post.credited_owner_email,
        post.credited_owner_manager,
        post.credited_owner_current_manager_email_deelhr,
        post.crediting_role,
        post.credited_owner_job_title as credited_owner_job_title,
        coalesce(post.credit_status, pre.crediting_status) as credit_status,
        coalesce(post.is_primary_territory, pre.is_primary_territory) as is_primary_territory,
        coalesce(pre.snapshot_date, current_date) as snapshot_date,
        coalesce(pre.is_live, true) as is_live,
        coalesce(pre.is_admin_synced, true) as is_admin_synced,
        coalesce(pre.is_window_exception, false) as is_window_exception,
        coalesce(post.requested_exception_days, pre.requested_exception_days) as requested_exception_days,
        coalesce(post.is_audit_override, pre.is_audit_override) as is_audit_override,
        post.audit_file_row, -- keeping this in so we can track the rows added in the googlesheet e.g. 50:50 split
        true as is_credit_status_due,
        true as is_credited
    from audit_requests_flow as post
        left join pre_audit as pre
            on
                post.uid = pre.uid

    where (post.adjustment_type = 'overwrite' and post.split_credit_rank > 1) or (post.adjustment_type = 'addition')
),

google_sheet_overrides as (
    select
        {{ dbt_utils.generate_surrogate_key(['la.organization_id', 'la.crediting_value_rule', 'la.credit_at', 'la.uid']) }} as uid,
        to_date(la.credit_at) as credit_date,
        la.crediting_month,
        la.account_id,
        coalesce(do.account_name, do.name) as company_name,
        la.credited_owner_id,
        la.organization_id,
        la.contract_id::string as contract_id,
        la.contract_category,
        la.crediting_value_rule,
        la.revenue_stream_id,
        la.crediting_window_start,
        la.crediting_window_end as crediting_window_end_adjusted,
        null as comp_split_proportion,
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
                when om.crediting_role = 'Expansion' then 'Expansion' -- assigning all deals assigned to GWC as expansion as per request from revops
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
        la.sheet_row as audit_file_row,
        case
            when la.crediting_role = 'Expansion' then true
            when la.crediting_role = 'New Business' and credit_status = 'New' then true
            when la.crediting_role = 'Both' then true
            else false
        end as is_credit_status_due,
        is_credit_status_due and la.is_primary_territory as is_credited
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
    select * from additional_credits
    union all
    select * from google_sheet_overrides
),

final as (
    select
        row_number() over (order by credit_date, organization_id, contract_id, crediting_value_rule, uid) as id,
        *,
        credit_date as credit_at -- the engineers need this in the front end but we will remove this when they move the dates over
    from unified
    where credit_date >= '2024-05-01' -- Show only May forward
)

select * from final
