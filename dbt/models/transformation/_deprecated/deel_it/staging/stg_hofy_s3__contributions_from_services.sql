-- stg_hofy_s3__contributions_from_services.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_contributions_from_services') }}

),

final as (

    select
        "cogs_cm1_usd" as cogs_cm1_usd,
        "cogs_usd_mdm" as cogs_usd_mdm,
        "cogs_usd_non_hofy_device_charge" as cogs_usd_non_hofy_device_charge,
        "cogs_usd_saas" as cogs_usd_saas,
        "invoice_entry_id" as invoice_entry_id,
        "invoice_entry_type" as invoice_entry_type,
        "invoice_time" as invoice_time,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "reporting_date" as reporting_date,
        "tcv_usd" as tcv_usd,
        "tcv_usd_mdm" as tcv_usd_mdm,
        "tcv_usd_non_hofy_device_charge" as tcv_usd_non_hofy_device_charge,
        "tcv_usd_saas" as tcv_usd_saas

    from source

)

select * from final
