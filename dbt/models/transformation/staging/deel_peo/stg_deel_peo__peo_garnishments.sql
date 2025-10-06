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
        rejected_at::timestamp_tz as rejected_at,
        requested_at::timestamp_tz as requested_at,
        activated_at::timestamp_tz as activated_at,
        settled_at::timestamp_tz as settled_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_peo_stream', 'peo_garnishments') }}
    where "_meta/op" != 'd'
)

select *
from final
