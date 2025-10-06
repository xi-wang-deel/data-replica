-- stg_deel_public_eor__amendment_logs.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly', 'eor'],
    enabled = False
) }}

with final as (
    select

        -- IDs
        id as log_id,
        actioned_by as actioner_user_id,
        eor_sow_id,
        previous_log_id,

        -- Strings
        action,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at


    from {{ source('deel_public','eor_sow_amendment_logs') }}
    where _fivetran_deleted = false
)

select *
from final
