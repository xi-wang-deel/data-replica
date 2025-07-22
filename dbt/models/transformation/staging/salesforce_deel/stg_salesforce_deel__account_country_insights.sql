-- stg_salesforce_deel__account_country_insights.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
) }}

with final as (
    select
    --IDs
        id as account_country_id,
        account_c as account_id,
        created_by_id as created_by_id,

        --String
        name as account_country_name,
        country_c as country_name,
        product_list_c as product_list,

        --Numeric
        committed_number_of_contracts_c as committed_number_of_contracts,
        committed_revenue_c as committed_revenue,
        estimated_number_of_employees_c as estimated_number_of_employees,
        number_of_contracts_c as number_of_contracts,
        revenue_c as last_2_months_revenue,

        --Date
        created_date,
        last_modified_date
    from
        {{ source('salesforce','account_country_insights_c') }}
    where not is_deleted
)

select * from final
