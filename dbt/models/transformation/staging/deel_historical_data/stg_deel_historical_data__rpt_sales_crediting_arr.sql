-- stg_deel_historical_data__rpt_sales_crediting_arr.sql

{{ config(
    materialized = 'view',
    schema = 'deel_historical_data',
    tags = []
) }}

with final as (
    select
        -- IDs
        uid,
        id,
        account_id,
        organization_id::int::text as organization_id,
        contract_id::int::text as contract_id,
        'CORE' as crediting_owner_type,
        credited_owner_id as crediting_owner_id,
        revenue_stream_id::int::text as revenue_stream_id,

        -- Strings
        company_name,
        to_date(concat(crediting_month, '-01')) as crediting_month,
        crediting_value_rule,
        contract_category,
        segment,
        region,
        sub_region,
        credited_owner_team as crediting_owner_team,
        credited_owner_name as crediting_owner_name,
        credited_owner_email as crediting_owner_email,
        credited_owner_manager as crediting_owner_manager,
        credited_owner_current_manager_email_deelhr,
        crediting_role,
        credited_owner_job_title as crediting_owner_job_title,
        credit_status as crediting_status,

        -- Numerics
        comp_split_proportion,
        credited_mrr as crediting_mrr,
        credited_arr as crediting_arr,
        audit_file_row,
        requested_exception_days,

        -- Booleans
        is_live,
        is_admin_synced,
        is_window_exception,
        is_credit_status_due,
        is_credited,
        is_audit_override,
        is_primary_territory,

        -- Timestamps
        credit_date as crediting_date,
        crediting_window_start,
        crediting_window_end,
        snapshot_date

    from {{ source('historical_data', 'rpt_sales_crediting_arr') }}
    where credit_at < '2024-12-07' -- cut off used for finalised November comp run
)

select *
from final
