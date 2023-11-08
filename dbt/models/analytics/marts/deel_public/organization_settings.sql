{{
  config(
    materialized = 'table',
    schema = 'deel_public',
    unique_key = 'organization_settings_id',
    tags = ['hourly']
  )
}}

with final as (
    select *
    from {{ ref('stg_deel_public__organization_settings') }}
)

select * from final
