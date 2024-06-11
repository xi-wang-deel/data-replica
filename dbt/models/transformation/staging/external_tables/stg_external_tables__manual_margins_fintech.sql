-- stg_external_tables__manual_margins_fintech.sql

    {{
      config(
        materialized = 'table',
        schema = 'external_tables',
        tags = ['daily']
      )
    }}

with transform as (
    select
        value:c12::varchar as transaction_id,
        value:c3::varchar as transaction_type,
        value:c4::varchar as sub_type,
        value:c5::varchar as provider,
        value:c6::varchar as type,
        value:c10::varchar as currency,
        value:c8::varchar as description,
        value:c9::number as amount_usd,
        value:c11::number as amount_lc,
        value:c7::boolean as is_updated,
        value:c1::date as updated_date,
        to_date(value:c2::varchar, 'MON YY') as month
    from
        {{ source('external_tables', 'ext_manual_margins_fintech') }}
    where is_updated = false
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['month','amount_usd','transaction_type','sub_type','provider','type','description']) }} as unique_key,
        transaction_id,
        -- Strings
        transaction_type,
        sub_type,
        provider,
        type,
        description,
        currency,
        -- Numerics
        amount_usd,
        amount_lc,
        -- Booleans
        is_updated,
        -- Dates
        -- Timestamps
        updated_date,
        month
        -- Semi-structured data
    from transform
)

select *
from final
