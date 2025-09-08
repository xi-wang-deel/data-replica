-- stg_hofy_s3__organization_new_user_equip_rate_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select
        "date_day" as date_day,
        "organization_id" as hofy_organization_id,
        "organization_country_name" as organization_country_name,
        "organization_country_is_core" as organization_country_is_core,
        "employee_id" as employee_id,
        "laptop_user_id" as laptop_user_id
    from {{ source('hofy_s3', 'mtr_organization_new_users_equipped_per_day') }}

)

select
    {{ dbt_utils.generate_surrogate_key(
        [
          'hofy_organization_id',
          'date_day', 
          'employee_id',
          'laptop_user_id'
        ]
    ) }} as unique_key,
    *
from source
