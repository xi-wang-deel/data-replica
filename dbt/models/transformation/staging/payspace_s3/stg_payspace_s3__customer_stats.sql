-- stg_payspace_s3__customer_stats

{{
  config(
    materialized = 'table',
    schema = 'payspace_s3',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with last_sync as (
    select
        date_trunc('month', transyearmonth::date) as month,
        max(_ingested_at) as last_ingested
    from {{ source('payspace_s3', 'customer_stats') }}
    group by 1
),

final as (
    select
        -- IDs
        case
            when c.companygroupid = '-' then null
            else round(c.companygroupid)
        end as payspace_organization_id,
        c.companyid as payspace_entity_id,

        -- Strings
        c.companyname as payspace_entity_name,
        case
            when c.revenuetype = '-' then 'Recurring'
            else c.revenuetype
        end as revenue_type,
        c.country,
        upper(left(c.billingcurrency, 3)) as billing_currency,
        c.agency,
        c.countryisocode as alpha_3_country_code,

        -- Booleans
        case
            when c.outsourcecustomer = '0' then false
            when c.outsourcecustomer = '-1' then true
            when c.outsourcecustomer = '-' then true
        end as is_managed_payspace,
        case
            when c.inactive = '0' then true
            when c.inactive = '-1' then false
            when c.inactive = '-' then true
        end as is_active,

        -- Numerics
        c.empcount::integer as employees_active,
        sum(c.amount) as amount_local,

        -- Dates
        c.transyearmonth::date as transaction_month,
        c._ingested_at as ingested_at

    from {{ source('payspace_s3', 'customer_stats') }} as c
        left join
            last_sync as ls
            on
                ls.month = transaction_month
                and c._ingested_at = ls.last_ingested
    where
        c.transyearmonth is not null
        --if we have more than one ingestion by month, we are gonna pick up the most recent one.
        --This can happens when we have bugs on payspace and we need to resync the ingestion
        and ls.month is not null
    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['payspace_organization_id', 'payspace_entity_id', 'transaction_month',
        'country', 'revenue_type', 'billing_currency', 'is_active']) }}
        as unique_key,
    *
from final
