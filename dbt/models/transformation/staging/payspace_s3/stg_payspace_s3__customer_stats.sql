-- stg_payspace_s3__customer_stats

{{
  config(
    materialized = 'table',
    schema = 'payspace_s3',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with union_seeds as (
    select *
    from {{ ref('march24_customer_stats') }}

    union all

    select *
    from {{ ref('april24_customer_stats') }}

    union all

    select *
    from {{ ref('may24_customer_stats') }}

    union all

    select *
    from {{ ref('june24_customer_stats') }}

    union all

    select *
    from {{ ref('july24_customer_stats') }}

    union all

    select *
    from {{ ref('august24_customer_stats') }}
),

final as (
    select
        -- IDs
        companygroupid as payspace_organization_id,
        companyid as payspace_entity_id,

        -- Strings
        companyname as payspace_entity_name,
        case
            when revenuetype = '-' then 'Recurring'
            else revenuetype
        end as revenue_type,
        country,
        upper(left(billingcurrency, 3)) as billing_currency,
        agency,
        countryisocode as alpha_3_country_code,

        -- Booleans
        case
            when outsourcecustomer = '0' then false
            when outsourcecustomer = '-1' then true
            when outsourcecustomer = '-' then true
        end as is_managed_payspace,
        case
            when inactive = '0' then true
            when inactive = '-1' then false
            when inactive = '-' then true
        end as is_active,

        -- Numerics
        empcount as employees_active,
        sum(amount) as amount_local,

        -- Dates
        transyearmonth as transaction_month

    from union_seeds
    where transyearmonth is not null
    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['payspace_organization_id', 'payspace_entity_id', 'transaction_month',
        'country', 'revenue_type', 'billing_currency', 'is_active']) }}
        as unique_key,
    *
from final
