-- stg_hofy_s3__organization_new_user_equip_rate_monthly.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'mtr_organization_new_user_equip_rate_per_month') }}

),

renamed as (

    select
        "count_employees_added" as count_employees_added,
        "count_first_laptops_issued" as count_first_laptops_issued,
        "date_month"::date as date_month,
        "frac_new_employees_issued_with_laptops" as frac_new_employees_issued_with_laptops,
        "organization_id" as hofy_organization_id

    from source

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(
            [
                'hofy_organization_id',
                'date_month'
            ]
        ) }} as unique_key,
        *
    from renamed

)

select * from final
