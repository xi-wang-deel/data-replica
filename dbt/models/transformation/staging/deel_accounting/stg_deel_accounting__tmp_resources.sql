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

with final as (

    select
        -- IDs
        id as sync_attempt_id,
        integration_id::varchar as integration_id,
        reference::varchar as reference_id,
        case
            when lower(type) in ('bill', 'shield_invoice') and contains(reference, 'deel') then replace(reference, 'deel')
            when lower(type) in ('bill', 'shield_invoice') then reference
        end as invoice_id,

        -- Strings
        lower(type) as sync_resource_type,
        lower(data:status)::varchar as sync_attempt_status,
        case
            {% for key, value in resource_types_mapping.items() -%}
                when sync_resource_type in ({{ value }}) then '{{ key }}'
            {% endfor -%}
        end as plugin,

        -- Booleans
        is_synced,
        iff(
            sync_resource_type in ('bill', 'shield_invoice')
            and is_synced = true,
            true, false
        ) as is_invoice_synced,
        iff(
            is_synced = false
            and (
                (data:error is not null and data:error::varchar != '{}')
                or (data:result is not null and data:result::varchar != '{}')
            ),
            true, false
        ) as is_error,

        -- Timestamps
        created_at::timestamp as sync_attempt_created_at,
        updated_at::timestamp as sync_attempt_updated_at,
        _fivetran_synced::timestamp as fivetran_synced_at,

        -- Semi-structured data
        data as data_json

    from {{ source('deel_accounting', 'resources') }}
    where _fivetran_deleted = false

)

select * from final
