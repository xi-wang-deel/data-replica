-- stg_deel_accounting__tmp_resources.sql

{{ config(
    materialized = 'view',
    schema = 'deel_accounting',
    tags = ['hourly']
) }}

-- mapping sync resource types to plugins
{% set resource_types_mapping = {
    'invoice_sync': "'bill', 'shield_invoice'",
    'payment_sync': "'bill_payment', 'invoice_payment', 'shield_invoice_payment'",
    'document_sync': "'bill_pdf', 'invoice_pdf', 'shield_invoice_pdf', 'bill_line_attachment', 'invoice_attachment'",
    'vendor_management': "'vendor', 'eor_vendor'"
} %}

with renamed as (

    select
        id as sync_attempt_id,
        integration_id::varchar as integration_id,
        reference::varchar as reference_id,
        case
            when lower(type) in ('bill', 'shield_invoice') and contains(reference, 'deel') then replace(reference, 'deel')
            when lower(type) in ('bill', 'shield_invoice') then reference
        end as invoice_id,

        lower(type) as sync_resource_type,
        lower(data:status)::varchar as sync_attempt_status,
        case
            {% for key, value in resource_types_mapping.items() -%}
                when sync_resource_type in ({{ value }}) then '{{ key }}'
            {% endfor -%}
        end as plugin,

        is_synced,
        iff(
            sync_resource_type in ('bill', 'shield_invoice')
            and is_synced = true,
            true, false
        ) as is_invoice_synced,
        iff(
            is_synced = false
            -- error should not be empty string in JSON
            and not coalesce(data:result:message::varchar = '""', data:result::varchar in ('[]', '""'), data:error::varchar = '[]'),
            true, false
        ) as is_error,

        created_at::timestamp as sync_attempt_created_at,
        updated_at::timestamp as sync_attempt_updated_at,
        _fivetran_synced::timestamp as fivetran_synced_at,

        data as v

    from {{ source('deel_accounting', 'resources') }}
    where _fivetran_deleted = false

),

final as (
    select
        -- IDs
        sync_attempt_id,
        integration_id,
        reference_id,
        invoice_id,

        -- Strings
        sync_resource_type,
        sync_attempt_status,
        plugin,
        -- error stored in different JSON objects and paths
        iff(
            is_error,
            coalesce(
                try_parse_json(v:result:message):Message,
                v:result:message,
                try_parse_json(v):result:detailed:AttachableResponse[0]:Fault:Error[0]:Message,
                try_parse_json(v:error):Message,
                try_parse_json(v:error):fault:error[0]:Message,
                try_parse_json(v:error):fault:error[0]:message,
                try_parse_json(v:error):Fault:Error[0]:Message,
                try_parse_json(v:result):Elements[0]:ValidationErrors[0]:Message,
                v:error[0]:message,
                try_parse_json(v):result:message,
                v:error:message,
                v:result:message,
                v:error:data,
                v:result,
                v:error
            )::varchar, null
        ) as error_message,

        -- Booleans
        is_synced,
        is_invoice_synced,
        is_error,

        -- Timestamps
        sync_attempt_created_at,
        sync_attempt_updated_at,
        fivetran_synced_at,

        -- Semi-structured data
        v as data_json

    from renamed

)

select * from final
