-- stg_seeds__deel_it_hardware_support

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        rental_length,
        hardware_support
    from {{ ref('hardware_support') }}

)

select * from final
