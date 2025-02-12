-- base_salesforce_deel__accounts

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

final as (
    select
        accounts.*,
        countries.alpha_2 as billing_country_code
    from
        accounts
        left join countries
            on accounts.account_billing_country_name = countries.name
)

select * from final
