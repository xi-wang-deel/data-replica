-- stg_deel_accounting__bills.sql

{{ config(
    materialized = 'view',
    schema = 'deel_accounting',
    tags = ['bi_daily']
) }}

with renamed as (

    select
        id::varchar as bill_sync_attempt_id,
        integrationid::varchar as integration_id,
        iff(contains(invoiceref, 'deel'), replace(invoiceref, 'deel'), invoiceref)::varchar as invoice_id,

        'bill' as sync_resource_type,
        case lower(status)
            when 'failed' then 'sync_failed'
            when 'succeeded' then 'sync_completed'
            when 'ignored' then 'sync_ignored'
        end as sync_attempt_status,

        -- error should not be empty string in JSON
        iff(sync_attempt_status = 'sync_failed' and parse_json(result)::varchar != '{}', true, false) as is_error,
        iff(sync_attempt_status = 'sync_completed', true, false) as is_synced,

        createdat::timestamp as sync_attempt_created_at,
        updatedat::timestamp as sync_attempt_updated_at,
        _fivetran_synced::timestamp as fivetran_synced_at,

        result as v

    from {{ source('deel_accounting', 'bills') }}
    where _fivetran_deleted = false

),

final as (

    select
        -- IDs
        bill_sync_attempt_id,
        integration_id,
        invoice_id,

        -- Strings
        sync_resource_type,
        sync_attempt_status,
        -- error stored in different JSON objects and paths
        iff(
            is_error = true,
            lower(coalesce(
                v:message,
                v:details:data:Message,
                v:data:error,
                v:data:Message,
                v:details:data:Detail,
                v:details:data
            ))::varchar, null
        ) as error_message,
        case
            when contains(error_message, 'is not a valid') then 'data validation error'
            when contains(error_message, 'timeout') then 'timeout error'
            when contains(error_message, 'permission') then 'permission error'
            when contains(error_message, 'subscription') then 'subscription error'
            when contains(error_message, 'contact with the specified contact details has been archived') then 'archived data error'
            when contains(error_message, 'request failed with status code') then 'request error'
            else 'other'
        end as error_type,

        -- Booleans
        is_error,
        is_synced,

        -- Timestamps
        sync_attempt_created_at,
        sync_attempt_updated_at,
        fivetran_synced_at,

        -- Semi-structured data
        v as data_json

    from renamed
    where
        error_message is null  -- include rows with no error message
        or (
            not error_message like any (  -- exclude irrelevant error messages
                '%invalid%reference%id%',
                '%authorised documents%',
                '%reached the limit%',
                '%amount%outstanding%',
                '%taxtype%code%cannot%be%used%',
                '%user_error%',
                '%invalid_key_or_ref%',
                '%account period closed%',
                '%business validation%'
            )
        )

)

select *
from final
