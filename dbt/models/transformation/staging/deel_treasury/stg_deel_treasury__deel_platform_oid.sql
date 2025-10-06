-- stg_deel_treasury__deel_platform_oid

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as deel_platform_id,
        oid as deel_platform_oid,
        created_at,
        _fivetran_synced

    from {{ source('deel_treasury', 'deel_platform_oid') }}
    where _fivetran_deleted = false
)
select * from final