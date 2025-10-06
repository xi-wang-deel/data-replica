-- stg_deel_vms__vendors.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_vms',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as vendor_id,
        public_id,
        organization_id,
        acknowledged_by as acknowledged_by_profile_id,

        -- Strings
        name as vendor_name,
        status as vendor_status,
        website_url,
        linkedin_url,
        logo_url,
        public_email,

        -- Removed from source
        null::varchar as notification_email,

        description as vendor_description,

        -- Timestamps
        created_at,
        updated_at,
        acknowledged_at

    from
        {{ source('deel_vms_stream', 'vendors') }}
    where
        "_meta/op" != 'd'
)

select *
from final
