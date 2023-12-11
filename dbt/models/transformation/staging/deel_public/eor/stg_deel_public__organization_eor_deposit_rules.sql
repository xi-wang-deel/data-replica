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
        months,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('deel_public', 'organization_eor_deposit_rules') }}
    where not _fivetran_deleted
)

select *
from final
