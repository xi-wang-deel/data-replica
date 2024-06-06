-- dim_products_of_interests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with stg_deel_public__organization_events as (
    select *
    from {{ ref('stg_deel_public__organization_events') }}
),

int_contracts as (
    select *
    from {{ ref('int_contracts') }}
),

employer_of_record as (
    select
        organization_id,
        'EMPLOYER_OF_RECORD' as product_activated,
        min(activated_at) as first_time_product_activated
    from int_contracts
    where
        contract_type_main = 'eor'
        and activated_at is not null
    group by 1
),

global_payroll as (
    select
        organization_id,
        'GLOBAL_PAYROLL' as product_activated,
        min(activated_at) as first_time_product_activated
    from int_contracts
    where
        contract_type_main = 'gp'
        and activated_at is not null
    group by 1
),

contractor_management as (
    select
        organization_id,
        'CONTRACTOR_MANAGEMENT' as product_activated,
        min(activated_at) as first_time_product_activated
    from int_contracts
    where
        contract_type_main = 'ic'
        and activated_at is not null
    group by 1
),

deel_hr as (
    select
        organization_id,
        payload:product::string as product_activated,
        min(created_at)::timestamp_ntz as first_time_product_activated
    from stg_deel_public__organization_events
    where
        event_type = 'PRODUCT_ACTIVATION'
        and payload:activated::boolean = true
        and payload:product::string = 'DEEL_HR'
    group by 1, 2
),

deel_engage as (
    select
        organization_id,
        payload:product::string as product_activated,
        min(created_at)::timestamp_ntz as first_time_product_activated
    from stg_deel_public__organization_events
    where
        event_type = 'PRODUCT_ACTIVATION'
        and payload:activated::boolean = true
        and payload:product::string = 'DEEL_ENGAGE'
    group by 1, 2
),

union_cte as (
    select *
    from employer_of_record
    union all
    select *
    from global_payroll
    union all
    select *
    from deel_hr
    union all
    select *
    from contractor_management
    union all
    select *
    from deel_engage
),

final as (
    select
        products_of_interests.organization_id,
        products_of_interests.product_of_interest_id,
        products_of_interests.product_name,
        products_of_interests.created_at as product_of_interest_created_at,
        union_cte.first_time_product_activated,
        datediff(minute, products_of_interests.created_at, union_cte.first_time_product_activated) as minutes_to_product_activation,
        coalesce(union_cte.first_time_product_activated is not null, false, true) as is_product_activated
    from {{ ref('stg_deel_public__organization_products_of_interests') }} as products_of_interests
        left join union_cte
            on
                products_of_interests.organization_id = union_cte.organization_id
                and products_of_interests.product_name = union_cte.product_activated
)

select * from final
