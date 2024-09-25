-- stg_hofy_s3__acquisition_by_month.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy', 'daily']
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'rpt_acquisition_performance_by_month') }}

),

renamed as (

    select
        "customer_acquisition_channel_l1" as customer_acquisition_channel_l1,
        "date_month" as date_month,
        "metric_name" as metric_name,
        "metric_value" as metric_value,
        "target_value" as target_value

    from source

),

final as (

    select
        {{
            dbt_utils.generate_surrogate_key([
                'date_month',
                'customer_acquisition_channel_l1',
                'metric_name'
            ])
        }} as unique_key,
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        metric_value,
        target_value
    from renamed

)

select * from final
