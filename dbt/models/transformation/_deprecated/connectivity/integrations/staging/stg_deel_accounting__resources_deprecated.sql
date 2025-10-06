-- stg_deel_accounting__resources.sql

{{ config(
    materialized = "view",
    schema = "deel_accounting",
    tags = ["hourly", "transform"],
    enabled = false
) }}

select
    -- IDs
    id as resource_id,
    integration_id,
    iff(
        lower(type) in ('bill', 'bill_payment', 'bill_pdf'),
        iff(contains(reference, 'deel'), replace(reference, 'deel'), reference),
        null
    )::string as invoice_id,
    iff(lower(type) = 'bill', data['vendor']['providerId'], null)::string as provider_vendor_id,
    iff(lower(type) = 'bill', data['vendor']['id'], null)::string as vendor_id,

    -- Strings
    lower(type) as type,
    iff(lower(type) = 'vendor', data['deel']['type'], null)::string as contractor_type,
    case
        when lower(type) in ('vendor', 'eor_vendor')
            then 'vendor_management'
        when lower(type) = 'bill'
            then 'bill_sync'
        when lower(type) in ('bill_payment', 'invoice_payment')
            then 'payment_sync'
        when lower(type) in ('bill_pdf', 'bill_line_attachment', 'invoice_attachment', 'invoice_pdf')
            then 'documents'
    end as module,

    case
        when check_json(data['result']) is not null
            then data['result']
        else coalesce(
            try_parse_json(data['result'])['detailed']['AttachableResponse'][0]['Fault']['Error'][0]['Message'],
            try_parse_json(data['result'])['Fault']['Error'][0]['Message'],
            try_parse_json(data['result'])['message']['Message'],
            try_parse_json(data['result'])['message']['Title'],
            try_parse_json(data['result'])['Message'],
            try_parse_json(data['result'])['message'],
            try_parse_json(data['result'])['Title']
        )::string
    end as provider_error_message,

    case
        when check_json(data['error']) is not null
            then data['error']
        else coalesce(
            try_parse_json(data['error'])['message'],
            try_parse_json(data['error'])['Message'],
            try_parse_json(data['error'])['Fault']['Error'][0]['Message'],
            try_parse_json(data['error'])['fault']['error'][0]['Message'],
            try_parse_json(data['error'])['fault']['error'][0]['message'],
            try_parse_json(data['error'])[0]['message'],
            try_parse_json(data['error'])[1]['message'],
            data['error']['data']
        )::string
    end as deel_error_message,

    lower(data['status'])::string as resource_status,

    -- Numerics
    -- Booleans
    is_synced,
    _fivetran_deleted,

    -- Dates
    -- Timestamps
    updated_at,
    --populate lost timestamp due to dev migration
    coalesce(created_at, '2022-11-27') as created_at,
    _fivetran_synced,
    dbt_updated_at,
    dbt_valid_from,
    dbt_valid_to

    -- Semi-structured data
from {{ ref('deel_accounting__resources_snapshot') }}
-- where try_to_number(resource_id) is null -- change in data source Nov '23 - new data type for primary key
