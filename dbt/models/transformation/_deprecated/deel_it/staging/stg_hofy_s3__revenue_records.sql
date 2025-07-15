-- stg_hofy_s3__revenue_records.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_revenue_records') }}

),

renamed as (

    select
        "arr_simple_gbp" as arr_simple_gbp,
        "arr_simple_usd" as arr_simple_usd,
        "cohort_start_date" as cohort_start_date,
        "company_size_segment" as company_size_segment,
        "contract_id" as contract_id,
        "deel_customer_type" as deel_customer_type,
        "end_user_country_code" as end_user_country_code,
        "end_user_state" as end_user_state,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "invoice_entry_id" as invoice_entry_id,
        "invoice_entry_type" as invoice_entry_type,
        "invoice_id" as invoice_id,
        "is_deel" as is_deel,
        "new_revenue_type" as new_revenue_type,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "reporting_date" as reporting_date,
        "reporting_month" as reporting_month,
        "revenue_gbp" as revenue_gbp,
        "revenue_stream_id" as revenue_stream_id,
        "revenue_stream_name" as revenue_stream_name,
        "revenue_usd" as revenue_usd,
        "source_table" as source_table

    from source

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(
            [
                'reporting_date',
                'invoice_entry_id',
                'contract_id'
            ]
        ) }} as unique_key,
        *
    from renamed

)

select * from final
