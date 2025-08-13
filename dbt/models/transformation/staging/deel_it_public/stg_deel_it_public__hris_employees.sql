-- stg_deel_it_public__hris_employees

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        created_at,
        updated_at,
        country,
        hris_platform,
        organization_id,
        user_id,
        team,
        is_active,
        start_on,
        imported_at,
        termination_on
    from {{ source('deelit_public_stream', 'hris_employees') }}
    --Remove deleted rows
    where "_meta/op" != 'd'
)

select * from final
