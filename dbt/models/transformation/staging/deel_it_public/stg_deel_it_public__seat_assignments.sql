-- stg_deel_it_public__seat_assignments

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id as seat_assignment_id,
        organization_contract_id,
        user_id,
        contract_addon_id,
        assigned_by,

        -- Status and dates
        status as seat_assignment_status,
        deactivated_on,
        declined_at,
        assigned_at,
        active_on,

        -- Timestamps
        created_at,
        created_by,
        updated_at,
        updated_by

    from {{ source('deelit_public_stream', 'seat_assignments') }}
    where "_meta/op" != 'd'

)

select *
from final
