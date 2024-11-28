-- stg_hofy_s3__organizations.sql

/*

NOTE ON HOFY ORGANIZATION_INT_ID
For Deel IT orgs that don't exist in the deel core platform we need to generate
an integer organization_id to be used in downstream joins (as the DBT models
use numeric(38,0) organization_id values as the main joining field). For Deel
IT organizations there no longer is a concept of a unique integer ID so we need
to create one here. We do so by:

- Taking a repeatable hash of the org_uuid yielding a 12 digit integer
- Ensuring it is positive and greater than the max feasible Deel customer
organization count - currently at 160,000 so we start at 100,000,000

This should yield a consistent over time id for each Deel IT customer. There
is the possibility of hash collision here which we check for with a uniqueness
test on the organization_id field.
*/

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy']
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'dim_organizations') }}

),

final as (

    select
        "hofy_organization_id" as hofy_organization_id,
        "deel_uuid" as deel_organization_uuid,
        100000000 + abs(hash("hofy_organization_id")) as hofy_organization_int_id,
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
