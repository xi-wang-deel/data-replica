--stg_legalpad_salesforce__opportunitylineitem.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- IDs
        ID as opportunity_line_item_id,
        opportunity_id,
        pricebook_entry_id,
        product_2_id,
        beneficiary_applicant_c,
        created_by_id,
        last_modified_by_id,

        -- Strings
        name,
        description,
        product_family_c,

        -- Numerics
        quantity,
        total_price,
        unit_price,
        list_price,

        -- Dates
        created_date,
        last_modified_date,
        system_modstamp,
        pcmp_service_start_date_c
    from {{ source('salesforce_legalpad', 'opportunity_line_item') }}
    where is_deleted = false
    )
select
    *
from
    source