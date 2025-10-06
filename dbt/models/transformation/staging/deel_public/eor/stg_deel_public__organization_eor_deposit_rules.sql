-- stg_deel_public__organization_eor_deposit_rules.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'eor_deposit_rule_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as eor_deposit_rule_id,

        -- IDs
        organization_id,

        -- Strings
        country,

        -- Numerics
        try_to_number(months::varchar) as months,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

    from {{ source('deel_public_stream', 'organization_eor_deposit_rules') }}
    where not "_meta/op" != 'd'
)

select *
from final
