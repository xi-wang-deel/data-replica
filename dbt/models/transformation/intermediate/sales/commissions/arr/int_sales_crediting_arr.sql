-- int_sales_crediting_arr
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'hourly'
) }}

with audits as (
    select
        uid,
        account_id,
        company_name,
        organization_id,
        crediting_owner_id,
        contract_id,
        crediting_date,
        crediting_month,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        crediting_mrr * comp_split_proportion as crediting_mrr,
        crediting_arr * comp_split_proportion as crediting_arr,
        crediting_window_start,
        crediting_window_end,
        credit_owner_email as crediting_owner_email,
        crediting_owner_name,
        crediting_role,
        crediting_owner_job_title,
        crediting_owner_manager,
        crediting_status,
        is_primary_territory,
        snapshot_date,
        is_live,
        is_admin_synced,
        is_audit_override,
        audit_file_row,
        is_credit_status_due,
        is_credited
    from {{ ref('int_sales_crediting_arr_audits') }}
    -- where crediting_date >= '2024-12-07' -- November conmp was finalised on 6/12 so we will take the new infra from 07/12 

),

pre_audit as (
    select * from {{ ref('int_sales_crediting_arr_pre_audit') }}
    where crediting_date >= '2024-12-07' -- November conmp was finalised on 6/12 so we will take the new infra from 07/12 
),

credit_logic as (
    select * exclude (id, current_date_crediting_date, data_source)
    from pre_audit
    where
        uid not in (select uid from audits)
),

historical_data as (
    select
        uid,
        account_id,
        company_name,
        organization_id,
        crediting_owner_id,
        contract_id,
        crediting_date,
        crediting_month,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        crediting_mrr,
        crediting_arr,
        crediting_window_start,
        crediting_window_end,
        crediting_owner_email,
        crediting_owner_name,
        crediting_role,
        crediting_owner_job_title,
        crediting_owner_manager,
        crediting_status,
        is_primary_territory,
        snapshot_date,
        is_live,
        is_admin_synced,
        is_audit_override,
        audit_file_row,
        is_credit_status_due,
        is_credited
    from {{ ref('stg_deel_historical_data__rpt_sales_crediting_arr') }}
    where uid not in (select uid from pre_audit) -- needed to remove credits where the invoice failed and then repaid so the credit appears in the old snapshot and the new data
),

unioned as (
    select * from credit_logic

    union all

    select * from audits

    union all

    select * from historical_data
),

final as (
    select
        row_number() over (order by crediting_date, organization_id, contract_id, crediting_value_rule, uid) as id,
        *
    from unioned
)

select * from final
