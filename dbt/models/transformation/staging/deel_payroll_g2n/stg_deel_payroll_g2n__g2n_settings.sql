-- stg_deel_payroll_g2n__g2n_settings.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'g2n_setting_id',
    tags = ['hourly']
) }}



with final as (
    select

        -- IDs
        id::text as g2n_setting_id,
        legal_entity_id,

        -- Strings
        key::text as g2n_setting_key,

        -- Numerics
        -- Booleans
        enabled as is_enabled,

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n', 'g2n_settings') }}
    where _fivetran_deleted = false
)

select *
from final
