-- stg_deel_time_off_stream__employments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_time_off_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
         -- IDs
        id as time_off_employment_id,
        uid,
        profile_id,
        contract_id,
        eor_legal_entity_id,
        client_legal_entity_id,

        -- Strings
        "_meta/op" as meta_op,
        status,
        country,
        state,
        worker_type,

        -- Numerics
        part_time_percentage,

        -- Booleans
        is_ended,

        -- Dates
        start_date,
        accrual_start_date,
        request_start_date,
        end_date,
        organization_start_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_time_off_stream', 'employments') }}
    where "_meta/op" != 'd'
)

select *
from final
