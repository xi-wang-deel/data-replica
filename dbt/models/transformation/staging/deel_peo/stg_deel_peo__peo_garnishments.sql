--stg_deel_peo__peo_garnishments.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_garnishment_id,
        public_id,
        peo_contract_id,
        peo_file_id,
        deel_requested_profile_id,
        organization_id,

        -- Strings
        name,
        reject_reason,
        status,

        -- Timestamps
        rejected_at,
        requested_at,
        activated_at,
        settled_at,
        created_at,
        updated_at

    from {{ source('deel_peo', 'peo_garnishments') }}
    where _fivetran_deleted = false
)

select *
from final
