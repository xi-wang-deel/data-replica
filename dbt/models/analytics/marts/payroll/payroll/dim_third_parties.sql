-- dim_third_parties.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with third_parties as (
    select *
    from {{ ref('int_third_parties') }}
),

final as (
    select
        -- IDs
        unique_key,
        third_party_id,
        external_method_id,
        legal_entity_id,

        -- Strings
        third_party_name,
        third_party_label,
        third_party_country,
        third_party_type,
        default_payer,
        remittance_cadence,
        remittance_cadence_description,
        original_name,
        full_name,
        address_line_1,
        address_line_2,
        city,
        postal_code,
        province_state,
        country_code,
        bank_name,
        bank_country_code,
        currency,
        iban,
        swift_bic,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from third_parties
)

select *
from final
