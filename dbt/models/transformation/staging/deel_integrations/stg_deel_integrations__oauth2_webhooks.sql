-- stg_deel_integrations__oauth2_webhooks

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['daily']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as webhook_id,
        organization_id::varchar as organization_id,

        -- Strings
        status as webhook_status,
        name as webhook_name,
        api_version,
        case
            when internal = true then 'internal'
            when contains(url, 'zapier.com') then 'indirect'
            else 'direct'
        end as webhook_type,
        url as webhook_url,
        events as webhook_events,
        {{ nullify('description') }} as webhook_description,

        -- Numerics
        row_number() over (
            partition by webhook_id
            order by dbt_valid_from
        ) as version_number,


        -- Booleans
        internal as is_internal,
        hidden as is_hidden,
        dbt_valid_to is null as is_current_version,
        _fivetran_deleted as is_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp as created_at,
        updated_at::timestamp as updated_at,
        dbt_valid_from::timestamp as valid_from,
        {{ coalesce_to_infinity('dbt_valid_to') }} as valid_to,
        _fivetran_synced::timestamp as fivetran_synced_at

        -- Semi-structured data
    from {{ ref('deel_integrations__webhooks_snapshot') }}
    where deleted_at is null /* no longer is populated */

)

select *
from final
