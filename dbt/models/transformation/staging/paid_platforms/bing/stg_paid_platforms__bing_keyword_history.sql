-- stg_paid_platforms__bing_keyword_history.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id,
        name,
        modified_time
    from {{ source('bing_ads', 'keyword_history') }}
)

select * from final
