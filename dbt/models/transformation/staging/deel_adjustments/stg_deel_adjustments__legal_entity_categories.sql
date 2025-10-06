-- stg_deel_adjustments__legal_entity_categories

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_category_id,
        legal_entity_id,
        adjustment_category_id,
        last_updated_by_id,
        client_component_id,

        -- Timestamps
        updated_at,
        created_at

    from
        {{ source('deel_adjustments_stream', 'legal_entity_categories') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
