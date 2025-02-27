-- int_sales_crediting_arr_live_outbound.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with final as (
    select
        uid,
        crediting_date,
        crediting_month,
        company_name,
        crediting_owner_id,
        organization_id,
        contract_id,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        crediting_window_start,
        crediting_window_end,
        crediting_mrr,
        crediting_arr,
        crediting_owner_name,
        crediting_owner_email,
        crediting_owner_manager,
        crediting_role,
        crediting_owner_job_title,
        lower(crediting_status) as crediting_status, -- needs to be lower case as requested by engineers
        is_primary_territory,
        is_admin_synced,
        is_credited,
        dbt_valid_from as updated_at,
        iff(dbt_valid_to is not null, true, false) as is_deleted_uid
    from {{ ref('export_deel_snowflake__sales_crediting_arr_live') }}
    qualify (row_number() over (partition by uid order by dbt_valid_from desc) = 1) -- this is used to pull in the updated and deleted uids
)

select * from final
