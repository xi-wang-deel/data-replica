-- stg_deel_time_off__approval_rules.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as ID,
        time_off_type_id::string as time_off_type_id,
        uid::string as uid,

        -- Strings
        description,

        -- Numerics
        min_tracking_unit_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'approval_rules') }}
    where "_meta/op" != 'd'
)

select *
from final
