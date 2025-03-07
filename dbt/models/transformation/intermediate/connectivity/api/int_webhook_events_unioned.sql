-- int_webhook_events_unioned

{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'connectivity',
    incremental_strategy='delete+insert',
    unique_key=['unique_key'],
    tags = ['daily']
  )
}}

with unioned as (
-- noqa: disable=all
    {% if not is_incremental() %}
    -- Include old table only in the first run
    select * exclude (fivetran_synced_at, is_deleted)
    from {{ ref('stg_deel_oauth2__events') }}

    union  -- Union only needed on the first run
    {% endif %}

    -- Always include new table
    select * exclude (fivetran_synced_at, is_deleted)
    from {{ ref('stg_deel_integrations__oauth2_events') }}
    {% if is_incremental() %}
        where event_updated_at >= (select max(event_updated_at)::date from {{ this }})
    {% endif %}

),

final as ( -- noqa: enable=all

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
    qualify row_number() over (partition by unique_key order by event_updated_at desc) = 1

)

select *
from final
