-- stg_salesforce_deel__product_info.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}


with final as (
    select
        -- IDs
        id as product_name_id,
        created_by_id,
        last_modified_by_id,

        -- Strings
        name as product_name,
        product_code,
        description,
        family,
        billing_c as billing,
        product_type_c as product_type,

        -- Numerics

        -- Timestamps
        created_date as product_created_at,
        last_modified_date as product_last_modified_date,

        -- Booleans
        is_active

    from {{ source('salesforce', 'product_2') }}
    where not is_deleted
        and not _fivetran_deleted
)

select * from final
