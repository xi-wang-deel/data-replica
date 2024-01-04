-- stg_deel_public__contract_requirement_product_types.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as contract_requirement_product_type_id,
        contract_requirement_id,

        -- Strings
        product_type,
        who_should_provide_documents,
        required_type,

        -- Timestamps
        required_since,
        show_to_new_contracts_since,
        created_at,
        updated_at

    from {{ source('deel_public', 'contract_requirement_product_types') }}
    where _fivetran_deleted = false
)

select *
from final
