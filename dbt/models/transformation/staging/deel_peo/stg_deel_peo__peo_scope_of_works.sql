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
        created_at,
        updated_at
        -- Semi-structured data



    from {{ source('deel_peo', 'peo_scope_of_works') }}
    where _fivetran_deleted = false
)

select *
from final
