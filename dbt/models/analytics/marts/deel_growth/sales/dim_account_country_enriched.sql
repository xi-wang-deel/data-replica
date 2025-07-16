-- dim_account_country_enriched.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['hourly']
) }}

with final as (
    select
        unique_key,
        account_id,
        organization_id,
        country_iso_2,
        country_name,
        contract_product_list,
        country_source_list,
        estimated_employee_count,
        last_2_months_revenue,
        active_contracts
    from {{ ref('int_account_country_enriched') }}
)

select * from final
