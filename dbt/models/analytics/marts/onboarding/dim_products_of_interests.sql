-- dim_products_of_interests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with core_product as (
    select
        organization_id,
        case
            when contract_type_main = 'gp' then 'GLOBAL_PAYROLL'
            when contract_type_main = 'ic' then 'CONTRACTOR_MANAGEMENT'
            when contract_type_main = 'eor' then 'EMPLOYER_OF_RECORD'
            when contract_type_main = 'peo' then 'PEO'
        end as product_activated,
        min(activated_at::date) as first_time_product_activated
    from
        {{ ref('int_contract_activity_daily') }}
    where
        contract_type_main in ('gp', 'ic', 'eor', 'peo')
        and
        activated_at is not null
    group by
        1, 2
),


deel_hr as (
    select
        organization_id,
        'DEEL_HR' as product_activated,
        min(reporting_date::date) as first_activation
    from
        {{ ref('int_organization_deelhr_daily') }}
    where
        has_setup_moment_on_date
    group by
        1, 2
),

deel_engage as (
-- deel engage product is only activated when the three engage subproducts are activated, therefore we need the having clause
    select
        organization_id,
        'DEEL_ENGAGE' as product_activated,
        min(created_at)::timestamp_ntz as first_activation
    from {{ ref('stg_deel_public__organization_events') }}
    where
        lower(event_type) = 'product_activation'
        and payload['activated']::boolean = true
        and lower(payload['product']::string) in ('deel_engage_performance', 'deel_engage_learning', 'deel_engage_career')
    group by
        1, 2
    having
        count(distinct lower(payload['product']::string)) = 3
),

union_cte as (
    select *
    from core_product
    union all
    select *
    from deel_hr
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
