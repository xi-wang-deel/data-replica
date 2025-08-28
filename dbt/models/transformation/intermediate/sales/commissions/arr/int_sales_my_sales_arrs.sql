-- int_sales_my_sales_arrs.sql

{{
  config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
  )
}}

with

rev_streams_ids as ( -- Removes crediitng rule duplicates
    select *
    from {{ ref('stg_seeds__crediting_value_rev_streams') }}
    qualify row_number() over (partition by crediting_value_rule order by revenue_stream_id) = 1
),

final as (
    select
        arrs.my_sales_arr_id,
        arrs.credit_id,
        arrs.credit_at::date as crediting_date,
        arrs.crediting_month::date as crediting_month,
        arrs.company_name,
        arrs.organization_id,
        sc.sf_account_id as account_id,
        arrs.contract_id,
        arrs.contract_category,
        arrs.crediting_value_rule,
        rs.revenue_stream_id,
        arrs.crediting_window_start,
        arrs.crediting_window_end,
        arrs.credited_mrr,
        arrs.credited_arr,
        coalesce(arrs.crediting_owner_id, com.crediting_owner_id) as credited_owner_id,
        coalesce(
            arrs.credited_owner_job_title,
            arrs.crediting_owner_job_title,
            com.crediting_owner_job_title
        ) as credited_owner_job_title,
        arrs.credited_owner_name,
        arrs.credited_owner_email,
        coalesce(com.crediting_owner_manager, arrs.credited_owner_manager) as credited_owner_manager,
        coalesce(arrs.crediting_role, com.crediting_role) as crediting_role,
        arrs.credit_status,
        arrs.is_credited,
        arrs.is_primary_territory,
        arrs.is_audited,
        arrs.created_at,
        arrs.updated_at

    from {{ ref('stg_deel_public__my_sales_arrs') }} as arrs
        left join rev_streams_ids as rs
            on arrs.crediting_value_rule = rs.crediting_value_rule
        left join {{ ref('stg_deel_public__salesforce_accounts') }} as sc
            on arrs.organization_id = sc.organization_id::string
        left join {{ ref('int_sales_crediting_owner_meta') }} as com
            on
                arrs.credited_owner_email = com.crediting_owner_email
                and coalesce(arrs.credit_at, arrs.crediting_month)::date = com.partition_date
)

select *
from final
