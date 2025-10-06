-- stg_deel_public__custom_termination_reasons.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}


select

    -- IDs
    c_termi.id as custom_termination_reason_id,
    c_termi.organization_id,

    -- Strings
    c_termi.name,
    c_termi.description,
    s_termi.name as suggested_termination_reason,
    -- Numerics

    -- Booleans

    -- Timestamps
    c_termi.created_at::timestamp_tz as created_at,
    c_termi.updated_at::timestamp_tz as updated_at,
    c_termi.cancelled_at::timestamp_tz as cancelled_at,

    -- Semi-structured data
    {{ fivetran_estuary_variant_mapping('hiring_types') }} as hiring_types,   

from {{ source('deel_public_stream', 'custom_termination_reasons') }} as c_termi
    left join {{ source('deel_public', 'suggested_termination_reasons') }} as s_termi
        on c_termi.suggested_termination_reason_id = s_termi.id
where c_termi."_meta/op" != 'd'
