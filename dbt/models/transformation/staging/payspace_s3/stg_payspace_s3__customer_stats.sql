-- stg_payspace_s3__customer_stats

{{
  config(
    materialized = 'table',
    schema = 'payspace_s3',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        case
            when companygroupid = '-' then null
            else round(companygroupid)
        end as payspace_organization_id,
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
        empcount::integer as employees_active,
        sum(amount) as amount_local,

        -- Dates
        transyearmonth::date as transaction_month

    from {{ source('payspace_s3', 'customer_stats') }}
    where transyearmonth is not null
    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['payspace_organization_id', 'payspace_entity_id', 'transaction_month',
        'country', 'revenue_type', 'billing_currency', 'is_active']) }}
        as unique_key,
    *
from final
