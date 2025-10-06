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
        coalesce(parse_json(status_reason_data)['error_description'], parse_json(status_reason_data)['description'])::varchar
            as status_error_description,
        parse_json(status_reason_data)['error_description_details']::varchar as status_error_description_details,
        currency,
        account_type,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        -- Semi-structured data
        parse_json(status_reason_data::varchar) as status_reason_data


    from {{ source('deel_fin_account_factory_stream', 'accounts') }}
    where "_meta/op" != 'd'
)

select *
from final
