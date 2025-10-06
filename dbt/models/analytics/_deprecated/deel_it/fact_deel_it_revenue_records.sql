-- fact_deel_it_revenue_records.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
    enabled = false
) }}

with final as (

    select

        -- ids
        contract_id,
        invoice_entry_id,
        invoice_id,
        organization_id,
        revenue_stream_id,

        -- strings
        company_size_segment,
        deel_customer_type,
        end_user_country_code,
        end_user_state,
        hofy_subsidiary_name,
        invoice_entry_type,
        new_revenue_type,
        organization_name,
        revenue_stream_name,
        source_table,

        -- numerics
        arr_simple_gbp,
        arr_simple_usd,
        revenue_gbp,
        revenue_usd,

        -- booleans
        is_deel,

        -- dates
        cohort_start_date,
        reporting_date,
        reporting_month

    from {{ ref('stg_hofy_s3__revenue_records') }}

)

select * from final
