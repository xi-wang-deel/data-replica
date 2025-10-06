--stg_deel_peo__peo_scope_of_works.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_scope_of_work_id,
        public_id as peo_scope_of_work_public_id,
        peo_contract_id,
        seniority_id,
        scope_id,

        -- Strings
        time_off_type,

        -- Numerics
        holidays,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data



    from {{ source('deel_peo_stream', 'peo_scope_of_works') }}
    where "_meta/op" != 'd'
)

select *
from final
