--int_cognism_account_user.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

with cognism_users as (
    select *
    from {{ ref('stg_cognism_account_user') }}
),

final as (
    select
        cu.*,
        ca.salesforce_account_id,
        ca.account_website as cognism_account_website
    from cognism_users as cu
        left join {{ ref('stg_cognism_account') }} as ca
            on cu.cognism_account_id = ca.cognism_id
    qualify 1 = row_number() over (partition by ca.cognism_id order by ca.account_enrichment_date desc)
)

select * from final
