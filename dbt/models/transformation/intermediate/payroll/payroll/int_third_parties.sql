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
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tp.third_party_id', 'tps.legal_entity_id']) }} as unique_key,
        tp.third_party_id,
        tp.external_method_id,
        tps.legal_entity_id,

        -- Strings
        tp.third_party_name,
        tp.third_party_label,
        tp.third_party_country,
        tp.third_party_type,
        tps.default_payer,
        tps.remittance_cadence,

        -- Numerics

        -- Booleans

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
)

select *
from final