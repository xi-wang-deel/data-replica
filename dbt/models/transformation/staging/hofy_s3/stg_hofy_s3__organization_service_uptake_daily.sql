-- stg_hofy_s3__organization_service_uptake_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'], 
    enabled = false
  )
}}

with final as (

    select
        "date_day" as date_day,
        "organization_id" as hofy_organization_id,
        "invoice_entry_id" as invoice_entry_id,
        "organization_billing_country_code" as organization_billing_country_code,
        "organization_billing_country_name" as organization_billing_country_name,
        "service_category" as service_category,
        "is_deel_it_organization" as is_deel_it_organization
    from {{ source('hofy_s3', 'mtr_organization_service_uptake_by_day') }}

)

select
  {{ dbt_utils.generate_surrogate_key(
        [
            'hofy_organization_id',
            'date_day',
            'invoice_entry_id'
        ]
    ) }} as unique_key,
    *
from final
