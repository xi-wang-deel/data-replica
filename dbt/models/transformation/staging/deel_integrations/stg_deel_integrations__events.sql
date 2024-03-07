-- stg_deel_integrations__events.sql

{{ config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['hourly']
) }}

-- mapping sync resource types to plugins
{% set resource_types_mapping = {
    'invoice_sync': "'bill', 'shield_invoice'",
    'payment_sync': "'bill_payment', 'invoice_payment', 'shield_invoice_payment'",
    'document_sync': "'bill_pdf', 'invoice_pdf', 'shield_invoice_pdf', 'bill_line_attachment', 'invoice_attachment'",
    'vendor_management': "'vendor', 'eor_vendor'"
} %}

-- last row per resource_id per day
with filtered as (

    select *
    from {{ source('deel_integrations', 'integration_transactions') }}
    where
        changed_at::date >= '2023-08-01'  -- having data from Aug 2023
    qualify  -- we currently have multiple rows by this partition and are expecting to see one row per day going forward
        row_number() over (partition by resource_id, changed_at::date order by changed_at desc) = 1

),

final as (

    select
        -- IDs
        id as event_id,
        resource_id::varchar as resource_id,
        integration_id::varchar as integration_id,
        employee_reference::varchar as raw_external_employee_id,
        iff(raw_external_employee_id is not null, {{ dbt_utils.generate_surrogate_key(['raw_external_employee_id', 'integration_id']) }}, null)
            as external_employee_id,
        legal_entity_id::varchar as legal_entity_id,

        -- Strings
        lower(integration_name) as integration_name,
        lower(type) as event_type,

        -- there are wrong statuses that should be considered as sync_failed
        iff(lower(status) not in ('sync_completed', 'sync_failed'), 'sync_failed', lower(status)) as event_status_cleaned,
        'sync' as event_category, -- can include plugin in the future

        -- to-do: requires more cleaning
        regexp_replace(trim(error_description), '[\\[\\]"]', '') as error_trimmed,
        iff(
            error_trimmed not in ('null', 'null, null', 'null, null, null, null', 'Done', 'GP: Done', 'isOk\\:true', ',isOk:true}', '}'),
            error_trimmed, null
        ) as error_message,

        -- error_message must exist to map to sync_failed
        case
            when event_status_cleaned = 'sync_completed' or error_message is null then 'sync_completed'
            when error_message is not null then 'sync_failed'
        end as event_status,

        case
            {% for key, value in resource_types_mapping.items() -%}
                when event_type in ({{ value }}) then '{{ key }}'
            {% endfor -%}
        end as accounting_plugin,

        -- Booleans
        iff(event_status = 'sync_completed', true, false) as is_synced,
        iff(event_status = 'sync_failed' and error_message is not null, true, false) as is_error,
        iff(event_type in ('bill', 'shield_invoice'), true, false) as is_invoice,
        iff(event_type in ('gp_employee', 'gp_expense', 'gp_time_off'), true, false) as is_gp_resource,
        _fivetran_deleted as is_deleted,

        -- Timestamps
        changed_at::timestamp as event_created_at,
        _fivetran_synced::timestamp as fivetran_synced_at

    from filtered

)

select * exclude (error_trimmed, event_status_cleaned)
from final
