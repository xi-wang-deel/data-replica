-- stg_hofy_s3__catalogue_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_active_catalogue_by_country_by_day') }}

),

renamed as (

    select
        "country" as country,
        "country_region" as country_region,
        "is_core_country" as is_core_country,
        "date_day" as date_day,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_id" as product_id,
        "product_name" as product_name,
        "product_tier" as product_tier,
        "variant_id" as variant_id,
        "sku" as sku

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
    where variant_id is not null -- these ~4.6k out of 3.1m rows are abandoned changes to country availability in the upstream denormalised variant logs table. variant_id is chosen here as it is the primary key for the variant logs table,
    -- we do not need to track non-changes to the variant. 
    qualify (row_number() over (partition by unique_key order by date_day desc) = 1)
)

select * from final
