-- int_deel_it_variants_log_events

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_events as (

    select
        created_at,
        model_id as variant_id,            -- Using the flattened Model.ID field from staging
        sku,                              -- Using the flattened Sku field from staging
        product_id,                        -- Using the flattened ProductID field from staging
        internal_in_organization_id,       -- Using the flattened InternalInOrganizationID field from staging
        availability,                      -- Using the flattened Availability field from staging
        is_active                          -- Using the flattened is_active field
    from {{ ref('stg_deel_it_public__audit_logs') }}
    where
        table_name = 'variants'
        and created_at > '2024-09-30' -- (1) JSON stored data key-value pairs were different before Sept 2024, and (2) we don't need the data before Q42024 anyway. 
        and model_id not in ('0', '00000000-0000-0000-0000-000000000000') -- a quirk of model id, can clarify with Egor or Tomasz why this happens 

),

org_id_to_uuid as (

    select
        id_deprecated,
        id
    from {{ ref('stg_deel_it_public__organizations') }}

),

final as (

    select
        raw_events.created_at,
        raw_events.variant_id,
        raw_events.sku,
        raw_events.product_id,
        coalesce(
            org_id_to_uuid.id,
            raw_events.internal_in_organization_id
        ) as internal_in_organization_id,
        raw_events.availability,
        raw_events.is_active
    from raw_events
        left join org_id_to_uuid
            on try_to_number(raw_events.internal_in_organization_id) = org_id_to_uuid.id_deprecated  -- if null, we dont get a join because its a uuid and we stick with its current value

)

select *
from final
