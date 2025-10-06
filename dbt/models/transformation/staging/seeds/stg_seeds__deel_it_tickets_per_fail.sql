-- stg_seeds__deel_it_tickets_per_fail

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        product_category,
        tickets_per_fail
    from {{ ref('tickets_per_fail') }}

)

select * from final
