-- standalone_mobility_sales_crediting_arr.sql
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['daily']
) }}

with final as (
    select
        uid,
        contract_id,
        process_id,
        crediting_owner_id,

        case_name,
        crediting_owner_name,
        crediting_owner_email,
        crediting_value_rule,

        crediting_arr,
        crediting_mrr,

        crediting_date,
        crediting_month
    from {{ ref('int_sales_standalone_mobility_crediting_arr') }}
)

select * from final
