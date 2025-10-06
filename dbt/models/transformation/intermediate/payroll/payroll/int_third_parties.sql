-- int_third_parties.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with third_parties as (
    select *
    from {{ ref('stg_deel_employment__third_parties') }}
),

third_parties_settings as (
    select *
    from {{ ref('stg_deel_employment__third_parties_settings') }}
    /* getting the most recent setting for each THIRD PARTY and ENTITY  */
    qualify row_number() over (partition by third_party_id, legal_entity_id order by created_at desc) = 1
),

liabilities_bank_dimensions as (
    select
        payment_method_id,
        client_ref,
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
        swift_bic
    from {{ ref('stg_deel_payments__method') }}
    where
        client_type = 'THIRD_PARTY_V1'
        and is_active_version = true
        and archived_at is null
        and deleted_at is null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tp.third_party_id', 'tps.legal_entity_id', 'bank.payment_method_id']) }} as unique_key,
        tp.third_party_id,
        tp.external_method_id,
        tps.legal_entity_id,
        bank.payment_method_id,

        -- Strings
        tp.third_party_name,
        tp.third_party_label,
        tp.third_party_country,
        tp.third_party_type,
        tps.default_payer,
        tps.remittance_cadence,
        tps.remittance_cadence_description,
        bank.original_name,
        bank.full_name,
        bank.address_line_1,
        bank.address_line_2,
        bank.city,
        bank.postal_code,
        bank.province_state,
        bank.country_code,
        bank.bank_name,
        bank.bank_country_code,
        bank.currency,
        bank.iban,
        bank.swift_bic,

        -- Numerics

        -- Booleans
        tp.is_archived,
        tp.is_mandatory_for_all_entities,

        -- Dates

        -- Timestamps
        case
            when tps.legal_entity_id is null then tp.created_at
            else tps.created_at
        end as created_at,

        case
            when tps.legal_entity_id is null then tp.updated_at
            else tps.updated_at
        end as updated_at

    from third_parties as tp
        inner join third_parties_settings as tps
            on tp.third_party_id = tps.third_party_id
        left join liabilities_bank_dimensions as bank
            on tp.third_party_id = bank.client_ref
)

select *
from final
