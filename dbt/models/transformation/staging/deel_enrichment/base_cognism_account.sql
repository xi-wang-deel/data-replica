--base_cognism_account
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

with final as (
    select
        *
    from {{ ref('stg_cognism_account') }}
    qualify 1 = row_number() over (partition by salesforce_account_id order by account_enrichment_date desc) --get the latest enriched record
)

select * from final
