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
    c_termi.created_at,
    c_termi.updated_at,
    c_termi.cancelled_at,

    -- Semi-structured data
    c_termi.hiring_types

from {{ source('deel_public', 'custom_termination_reasons') }} as c_termi
    left join {{ source('deel_public', 'suggested_termination_reasons') }} as s_termi
        on c_termi.suggested_termination_reason_id = s_termi.id
where c_termi._fivetran_deleted = 'false'
