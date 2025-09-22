--stg_deel_eor_experience__tax_reduction.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

select

    -- primary key
    id as tax_reduction_id,

    -- IDs
    taxreductionruleid as tax_reduction_rule_id,
    eorcontractid as eor_contract_id,
    invoiceid as invoice_id,

    -- Strings
    coalesce(applicationstatus, 'NOT_APPLIED') as application_status,
    client_confirmed_data as client_confirmed_data,

    -- Numerics
    -- Booleans
    clientconfirmed as has_client_confirmed,
    employeeconfirmed as has_employee_confirmed,
    -- Dates
    -- Timestamps
    slacksentat::timestamp_ntz as slack_sent_at,
    emailsentat::timestamp_ntz as email_sent_at,
    employeeconfirmedat::timestamp_ntz as employee_confirmed_at,
    createdat::timestamp_ntz as created_at,
    -- removed from source
    null::timestamp_ntz as deleted_at,
    applicationstatusupdatedat::timestamp_ntz as application_status_updated_at,
    clientconfirmedat::timestamp_ntz as client_confirmed_at,
    updatedat::timestamp_ntz as updated_at,
    slack_in_progress_sent_at::timestamp_ntz as slack_in_progress_sent_at,

    -- Custom
    case
        when has_client_confirmed = false then 'OPT_OUT'
        when has_client_confirmed = true then 'CONFIRMED'
        else 'NO_DECISION'
    end as client_status,
    case
        when has_employee_confirmed = false then 'OPT_OUT'
        when has_employee_confirmed = true then 'CONFIRMED'
        else 'NO_DECISION'
    end as employee_status


from {{ source('deel_eor_experience_stream', 'taxreduction') }}
where "_meta/op" != 'd'
