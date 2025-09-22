-- stg_deel_integrations__events.sql

{{ config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['bi_daily']
) }}

-- mapping sync resource types to plugins
{% set resource_types_mapping = {
    'invoice_sync': "'bill', 'shield_invoice'",
    'payment_sync': "'bill_payment', 'invoice_payment', 'shield_invoice_payment'",
    'document_sync': "'bill_pdf', 'invoice_pdf', 'shield_invoice_pdf', 'bill_line_attachment', 'invoice_attachment'",
    'vendor_management': "'vendor', 'eor_vendor'"
} %}

{% set error_message_contains = {
    'permission error': "'%not allowed to perform this action%', '%integration does not have permissions%', '%insufficient_permission%'",
    'employee data error': "'%couldn''t create employee data%', '%employee was terminated before onboarding%'",
    'vendor creation error': "'%could not create a vendor%'",
    'user input error': "'%user_error%'",
    'data validation error': "'%cannot sync because currency%', '%contract start date or scale is missing%', '%effective date: missing value%', 
        '%no country was detected%', '%is not a valid id for this document%', '%contract: missing columns%', 
        '%account provider id must not be empty%', '%employmentstatus of employment information history%', '%invalid currency type%', 
        '%contract end date: invalid date format%', '%currency: not a valid currency%', '%paid per: monthly is not part of the options%', 
        '%nationality: not a valid nationality%', '%account code%', '%bankbranchcode of bankinformation%', '%product area: value is not a number%',
        '%termination type%', '%account type not found%', '%jobhistory: missing columns%', '%invalid contract data change input%', 
        '%birth date: invalid date format%', '%employment type: inactive is not part of the options%', '%bankinformation: missing columns%',
        '%time-off and actual data miss-match%', '%time off in your integration overlaps%', '%base salary is missing%'",
    'file import error': "'%could not import the file attached to this expense%'",
    'file attachment error': "'%expense is missing attachment file%'",
    'file not found error': "'%file not found in deel%'",
    'accounting error': "'%valid_prd_reqd: insert transaction failure%', '%account period closed%', '%transaction date you specified is not within the date range%', 
        '%accountnumber of bankinformation: field is required%'",
    'payroll configuration error': "'%there is no payroll activated for this entity%'",
    'payment configuration error': "'%no payment account selected%'",
    'request error': "'%request failed with status code 403%'",
    'invalid reference error': "'%invalid reference id%', '%invalid_key_or_ref%'",
    'subscription error': "'%état de l''entreprise non valide%', '%suscripción%', '%invalid company status%', '%subscription%'",
    'timeout error': "'%timeout%'",
    'archived data error': "'%contact with the specified contact details has been archived%'",
    'data read error': "'%cannot read properties%'",
    'approval limit error': "'%the limit of invoices you can approve%'",
    'plugin error': "'%plugin is not enabled%'"
} %}

with sync_events as (  -- last sync event per resource_id per day

    select
        *,
        'sync' as event_category
    from {{ source('deel_integrations_stream', 'integration_transactions') }}
    where
        changed_at::date >= '2023-08-01'  -- having data from Aug 2023
        and lower(type) != 'integration_status_change'
        and lower(sim_status) is distinct from 'in_qa' -- exclude integrations still in QA
    qualify  -- dedup rows to one per resource and day
        row_number() over (partition by resource_id, changed_at::date order by changed_at desc) = 1

),

status_events as (  -- integration status change events

    select
        *,
        'integration_status_change' as event_category
    from {{ source('deel_integrations_stream', 'integration_transactions') }}
    where
        changed_at::date >= '2024-07-17'  -- the min date of data exist
        and lower(type) = 'integration_status_change'

),

unioned as (

    select *
    from sync_events
    union all
    select *
    from status_events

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
        contract_id,

        -- Strings
        lower(integration_name) as integration_name,
        event_category,
        lower(type) as event_type,
        lower(status) as event_status_cleaned,
        lower(sim_status) as onboarding_status,


        regexp_replace(trim(lower(error_description)), '[\\[\\]"]', '') as error_trimmed,
        /* below are not actual errors, hence mapping them to null */
        iff(
            error_trimmed not in ('null', 'null, null', 'null, null, null, null', 'done', 'gp: done', 'isok\\:true', ',isok:true}', '}', ''),
            error_trimmed, null
        ) as error_message,
        case
            when error_message is not null then
                case
                    {% for key, value in error_message_contains.items() -%}
                        when error_message like any ({{ value }}) then '{{ key }}'
                    {% endfor -%}
                    else 'other'
                end
        end as error_type,

        case
            when event_category = 'sync'
                then
                    case
                        when error_message is not null then 'sync_failed' /* error_message must exist to map to sync_failed */
                        when event_status_cleaned = 'sync_completed' or error_message is null then 'sync_completed'
                    end
            else event_status_cleaned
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
        iff(event_type = 'journal_entry', true, false) as is_gl,
        has_solution,
        "_meta/op" = 'd' as is_deleted,

        -- Timestamps
        changed_at::timestamp as event_created_at,
        _record_merged_at::timestamp as fivetran_synced_at

    from unioned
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
                '%business validation%',
                'validation passed',
                'dismissed due to empty lines'
            )
        )

)

select * exclude (error_trimmed, event_status_cleaned)
from final
