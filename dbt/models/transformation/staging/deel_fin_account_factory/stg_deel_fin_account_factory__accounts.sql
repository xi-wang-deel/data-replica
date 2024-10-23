-- stg_deel_fin_account_factory__accounts

{{ config(
    materialized = 'view',
    schema = 'deel_fin_account_factory',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as fin_account_id,
        platform_legal_entity_id as legal_entity_id,

        -- Strings
        provider_account_id,
        provider_account_number,
        provider_business_id,
        provider_wallet_id,
        status,
        provider,
        status_reason,
        coalesce(status_reason_data['error_description'], status_reason_data['description'])::varchar as status_error_description,
        status_reason_data['error_description_details']::varchar as status_error_description_details,
        currency,
        account_type,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at,
        -- Semi-structured data
        status_reason_data


    from {{ source('deel_fin_account_factory', 'accounts') }}
    where _fivetran_deleted = false
)

select *
from final
