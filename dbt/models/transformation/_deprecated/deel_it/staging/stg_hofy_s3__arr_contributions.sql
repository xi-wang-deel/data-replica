-- stg_hofy_s3__arr_contributions.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_arr_contributions') }}

),

renamed as (

    select
        "arr_gbp" as arr_gbp,
        "arr_type" as arr_type,
        "arr_usd" as arr_usd,
        "cohort_start_date" as cohort_start_date,
        "company_size_segment" as company_size_segment,
        "date_day" as date_day,
        "is_last_day_of_month" as is_last_day_of_month,
        "new_revenue_type" as new_revenue_type,
        "organization_id" as hofy_organization_id,
        "organization_name" as organization_name,
        "revenue_stream_id" as revenue_stream_id,
        "revenue_stream_name" as revenue_stream_name

    from source

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(
            [
                'hofy_organization_id',
                'revenue_stream_id',
                'date_day',
                'new_revenue_type',
                'arr_type'
            ]
        ) }} as unique_key,
        *
    from renamed

)

select * from final
