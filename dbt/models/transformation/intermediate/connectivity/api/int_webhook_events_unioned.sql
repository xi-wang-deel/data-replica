-- int_webhook_events_unioned

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['daily']
  )
}}

with unioned as ( -- TO-DO: make this incremental and run old table once

    select * exclude (fivetran_synced_at, is_deleted)
    from {{ ref('stg_deel_oauth2__events') }}  -- old table
    union
    select * exclude (fivetran_synced_at, is_deleted)
    from {{ ref('stg_deel_integrations__oauth2_events') }}  -- new table

),

final as (

    select
        unique_key,
        event_id,
        event_type_id,
        organization_id,
        event_created_at,
        event_updated_at,
        data_json,
        payload_json
    from unioned
    qualify row_number() over (partition by unique_key order by event_updated_at desc) = 1 -- 1 row duplicate

)

select *
from final
