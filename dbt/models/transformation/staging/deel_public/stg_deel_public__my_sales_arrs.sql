-- stg_deel_public__my_sales_arrs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as my_sales_arr_id,
        credit_id,
        credit_at,
        crediting_month,
        company_name,
        organization_id::string as organization_id,
        contract_id,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        try_to_date(crediting_window_start)::varchar as crediting_window_start,
        try_to_date(crediting_window_end)::varchar as crediting_window_end,
        credited_mrr,
        credited_arr,
        coalesce(snowflake_raw:"CREDITED_OWNER_ID"::string, snowflake_raw:"CREDITING_OWNER_ID"::string) as crediting_owner_id,
        coalesce(snowflake_raw:"CREDITED_OWNER_JOB_TITLE"::string, snowflake_raw:"CREDITING_OWNER_JOB_TITLE"::string) as crediting_owner_job_title,
        credited_owner_name,
        credited_owner_email,
        credited_owner_manager,
        credited_owner_job_title,
        crediting_role,
        credit_status,
        is_credited,
        is_primary_territory,
        is_audited,
        created_at,
        updated_at

    from {{ source('deel_public', 'my_sales_arrs') }}
    where _fivetran_deleted = false and deleted_at is null
)

select *
from final
