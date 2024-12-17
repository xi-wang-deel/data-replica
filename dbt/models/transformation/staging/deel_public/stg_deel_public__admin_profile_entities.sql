-- stg_deel_public__admin_profile_entities.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with entities_snapshot as (
    select
        *,
        row_number() over (partition by entity_role_profile_unique_key order by dbt_valid_from asc) as rank_valid_from --rank to later flag cases deleted before the macro existed
    from {{ ref('deel_public__base_admin_profile_entities_snapshot') }}
),

final as (
    select

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['id', 'dbt_valid_to']) }} as pk,

        -- IDs
        entity_role_profile_unique_key,
        id as entity_assignment_id,
        legal_entity_id,
        admin_profile_id,
        assignment_id,

        -- Strings
        type as entity_assignment_type,

        -- Numerics
        row_number() over (partition by entity_role_profile_unique_key order by dbt_valid_from desc) as entity_role_profile_order_desc,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        iff(rank_valid_from = 1, created_at, dbt_valid_from) as valid_from, -- to cover cases when the record was deleted before macro or new cases when the dbt_valid_from captures the following day
        iff(fivetran_deleted = true and dbt_valid_to is null, fivetran_synced, dbt_valid_to) as valid_to -- to cover cases when the record was deleted before macro

        -- Semi-structured data

    from entities_snapshot
)

select *
from final
