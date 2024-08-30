-- stg_hofy_s3__organizations.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy', 'daily']
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'dim_organizations') }}

),

final as (

    select
        "hofy_organization_id" as hofy_organization_id,
        "hofy_salesforce_account_id" as hofy_salesforce_account_id,
        "organization_name" as organization_name,
        "cognism_id" as cognism_id,
        "company_headcount_salesforce" as company_headcount_salesforce,
        "company_size_segment" as company_size_segment,
        "contract_signed_date" as contract_signed_date,
        "default_subsidiary_country_code" as default_subsidiary_country_code,
        "default_subsidiary_registered_company_number" as default_subsidiary_registered_company_number,
        "domain" as domain
    from source

)

select * from final
