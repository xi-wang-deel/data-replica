-- stg_seeds__deel_it_loaner_frequency

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        product_category,
        loaner_frequency
    from {{ ref('loaner_frequency') }}

)

select * from final
