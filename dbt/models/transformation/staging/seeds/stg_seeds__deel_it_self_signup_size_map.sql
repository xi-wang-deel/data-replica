-- stg_seeds__deel_it_self_signup_size_map

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        original_size,
        mapped_size
    from {{ ref('self_signup_size_map') }}

)

select * from final
