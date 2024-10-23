-- stg_hofy_s3__catalogue_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy']
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_active_catalogue_by_country_by_day') }}

),

renamed as (

    select
        "country" as country,
        "date_day" as date_day,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_id" as product_id,
        "product_name" as product_name,
        "product_tier" as product_tier,
        "variant_id" as variant_id

    from source

),

final as (

    select
        {{
            dbt_utils.generate_surrogate_key([
                'country',
                'date_day',
                'variant_id'
            ])
        }} as unique_key,
        *
    from renamed

)

select * from final
