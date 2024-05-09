--stg_deel_peo__peo_benefit_groups.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_benefit_group_id,
        peo_client_id,
        prism_group_id,

        -- Strings
        name,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_peo', 'peo_benefit_groups') }}
    where _fivetran_deleted = false
)

select *
from final
