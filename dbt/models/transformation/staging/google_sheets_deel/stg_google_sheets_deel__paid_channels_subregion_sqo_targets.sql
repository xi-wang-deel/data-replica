-- stg_google_sheets_deel__paid_channels_subregion_sqo_targets

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with raw as (
    select
       -- Timestamps
        to_date(month) as target_month,

        -- Strings
        subregion,
        primary_product as primary_product_code,

        -- Numerics
        sqos as sqo_target,
        non_demo_srls as non_demo_srl_target
    from {{ source('google_sheets', 'paid_channels_subregion_sqo_target') }}
),

final as (
    select
     {{ dbt_utils.generate_surrogate_key(['target_month','subregion', 'primary_product_code'] ) }} as unique_key,
     *
    from raw
)

select * from final
