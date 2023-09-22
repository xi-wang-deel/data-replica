-- gainsight_events

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'gainsight',
    tags = ['gainsight'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with eor_terminations as (
    select
        fc.organization_id,
        fc.client_profile_id as profile_id,
        ft.termination_id as tech_id,
        ft.status,
        ft.type,
        fec.employment_country,
        fec.employee_legal_name,
        fec.employee_email,
        ft.desired_end_date,
        ft.created_at,
        ft.updated_at
    from
        {{ ref('eor_termination_flows') }} as ft
        join {{ ref('fact_eor_contracts') }} as fec
            on fec.eor_contract_id = ft.eor_contract_id
        join {{ ref('fact_contracts') }} as fc
            on fc.contract_id = fec.contract_id
),

eor_amendments as (
    select
        fc.organization_id,
        eor.employee_profile_id as profile_id,
        eor_sow.eor_sow_id as tech_id,
        eor.employee_legal_name,
        eor.employee_email,
        eor.employment_country,
        iff(fc.client_signed_at is null, 'No', 'Yes') as is_ea_signed,
        eor.start_date,
        eor.created_at,
        fc.client_signed_at,
        eor_sow.created_at as eor_sow_created_at,
        eor_sow.employee_signed_at,
        eor_sow.client_signed_at as eor_sow_client_signed_at
    from
        {{ ref('fact_eor_contracts') }} as eor
        join {{ ref('fact_contracts') }} as fc
            on fc.contract_id = eor.contract_id
        join {{ ref('fact_eor_sow') }} as eor_sow
            on eor_sow.eor_contract_id = eor.eor_contract_id
),

eor_quotes as (
    select
        fc.organization_id,
        fc.client_profile_id,
        fc.contract_id as tech_id,
        eor.employee_profile_id as profile_id,
        cli.name,
        eor.job_title,
        cli.country,
        eor.employee_nationality,
        eor.total_deposit_paid_usd,
        eor.start_date,
        eor.quote_requested_at,
        eor.quote_responded_at,
        fc.contractor_signed_at,
        eor.first_deposit_paid_at
    from
        {{ ref('fact_eor_contracts') }} as eor
        join {{ ref('fact_contracts') }} as fc
            on fc.contract_id = eor.contract_id
        join {{ ref('dim_profile') }} as cli
            on coalesce(fc.client_profile_id,fc.creator_profile_id) = cli.profile_id
            -- add coalesce here as some eor contracts are not signed during the request period
),

eor_signed as (
    select
        fc.organization_id,
        eor.employee_profile_id as profile_id,
        fc.contract_id as tech_id,
        fc.contract_type,
        eor.employee_legal_name,
        eor.employee_email,
        eor.employment_country,
        datediff('days', eor.start_date, fc.contractor_signed_at) as days_to_start,
        fc.contractor_signed_at
    from
        {{ ref('fact_eor_contracts') }} as eor
        join {{ ref('fact_contracts') }} as fc
            on fc.contract_id = eor.contract_id
),

employee_agreement as (
    select
        fc.organization_id,
        eor.employee_profile_id as profile_id,
        fc.contract_id as tech_id,
        cs.contract_type,
        cs.status,
        eor.employee_legal_name,
        eor.employee_email,
        eor.employee_nationality,
        eor.employment_country,
        eor.total_deposit_paid_usd,
        eor.start_date,
        cs.updated_at
    from
        {{ ref('contract_snapshot') }} as cs
        join {{ ref('fact_eor_contracts') }} as eor
            on eor.contract_id = cs.contract_id
        join {{ ref('fact_contracts') }} as fc
            on fc.contract_id = eor.contract_id
    qualify row_number() over (partition by cs.contract_id order by cs.dbt_valid_from) = 1
),

-----------------------
-----------------------

final as (

-- Termination events
    select
        'EOR Termination Requested' as event,
        et.created_at::timestamp_tz as timestamp,
        et.organization_id,
        et.profile_id,
        et.tech_id,
        object_construct(
            'Date Requested', et.created_at::timestamp_tz,
            'Desired End Date', et.desired_end_date::timestamp_tz,
            'Ending Type', et.type,
            'Country', et.employment_country,
            'Employee Name', et.employee_legal_name,
            'Employee Email', et.employee_email
            ) as meta_data
    from eor_terminations as et

    union all

    select
        'EOR Termination Completed' as event,
        et.updated_at::timestamp_tz as timestamp,
        et.organization_id,
        et.profile_id,
        et.tech_id,
        object_construct(
            'Date Requested', et.created_at::timestamp_tz,
            'Desired End Date', et.desired_end_date::timestamp_tz,
            'Ending Type', et.type,
            'Country', et.employment_country,
            'Employee Name', et.employee_legal_name,
            'Employee Email', et.employee_email
            ) as meta_data
    from eor_terminations as et
    where et.status = 'COMPLETED'

    union all

    select
        'EOR Termination Cancelled' as event,
        et.updated_at::timestamp_tz as timestamp,
        et.organization_id,
        et.profile_id,
        et.tech_id,
        object_construct(
            'Date Requested', et.created_at::timestamp_tz,
            'Desired End Date', et.desired_end_date::timestamp_tz,
            'Ending Type', et.type,
            'Country', et.employment_country,
            'Employee Name', et.employee_legal_name,
            'Employee Email', et.employee_email
            ) as meta_data
    from eor_terminations as et
    where et.status = 'CANCELLED'

    union all

-- EOR Amendments
    select
        'EOR Amendment Requested' as event,
        ea.eor_sow_created_at::timestamp_tz as timestamp,
        ea.organization_id,
        ea.profile_id,
        ea.tech_id,
        object_construct(
            'Employee name', ea.employee_legal_name,
            'Employee email', ea.employee_email,
            'Employment country', ea.employment_country,
            'Start date', ea.start_date,
            'Is EA signed?', ea.is_ea_signed
        ) as meta_data
    from eor_amendments as ea
    where ea.eor_sow_created_at is not null

    union all

    select
        'EOR Amendment Signed by Client' as event,
        ea.eor_sow_client_signed_at::timestamp_tz as timestamp,
        ea.organization_id,
        ea.profile_id,
        ea.tech_id,
        object_construct(
            'Employee name', ea.employee_legal_name,
            'Employee email', ea.employee_email,
            'Employment country', ea.employment_country,
            'Amendment requested date', ea.created_at,
            'Is EA signed?', ea.is_ea_signed
        ) as meta_data
    from eor_amendments as ea
    where ea.eor_sow_client_signed_at is not null

    union all

    select
        'EOR Amendment Signed by Employee' as event,
        ea.employee_signed_at::timestamp_tz as timestamp,
        ea.organization_id,
        ea.profile_id,
        ea.tech_id,
        object_construct(
            'Employee name', ea.employee_legal_name,
            'Employee email', ea.employee_email,
            'Employment country', ea.employment_country,
            'Amendment requested date', ea.created_at,
            'Is EA signed?', ea.is_ea_signed
        ) as meta_data
    from eor_amendments as ea
    where ea.employee_signed_at is not null

    union all

-- EOR Qoutes
    select
        'EOR Quote Request' as event,

        eq.quote_requested_at::timestamp_tz as timestamp,
        eq.organization_id,
        eq.profile_id,
        eq.tech_id,
        object_construct(
            'EOR quote request', eq.quote_requested_at,
            'Client name', eq.name,
            'Job title', eq.job_title,
            'Client country', eq.country,
            'Employee nationality', eq.employee_nationality,
            'Start date', eq.start_date
        ) as meta_data
    from eor_quotes as eq
    where eq.quote_requested_at is not null

    union all

    select
        'EOR Quote Signed' as event,
        coalesce(eq.quote_responded_at, eq.contractor_signed_at)::timestamp_tz as timestamp,
        eq.organization_id,
        eq.profile_id,
        eq.tech_id,
        object_construct(
            'Client name', eq.name,
            'EOR quote requested', eq.quote_requested_at,
            'Client country', eq.country,
            'Employee nationality', eq.employee_nationality
        ) as meta_data
    from eor_quotes as eq
    where
        coalesce(eq.quote_responded_at, eq.contractor_signed_at) is not null
        and eq.client_profile_id is not null

    union all

    select
        'EOR Deposit Paid' as event,
        eq.first_deposit_paid_at::timestamp_tz as timestamp,
        eq.organization_id,
        eq.profile_id,
        eq.tech_id,
        object_construct(
            'Client name', eq.name,
            'EOR quote requested', eq.quote_requested_at,
            'Client country', eq.country,
            'Deposit amount', eq.total_deposit_paid_usd
        ) as meta_data
    from eor_quotes as eq
    where
        eq.first_deposit_paid_at is not null
        and eq.client_profile_id is not null

    union all

-- Misc
    select
        'EOR Employee Signed' as event,
        es.contractor_signed_at::timestamp_tz as timestamp,
        es.organization_id,
        es.profile_id,
        es.tech_id,
        object_construct(
            'Employee name', es.employee_legal_name,
            'Employee email', es.employee_email,
            'Employment country', es.employment_country,
            'Days to start:', es.days_to_start
        ) as meta_data
    from eor_signed as es
    where
        es.contract_type = 'employee'
        and es.contractor_signed_at is not null

    union all

    select
        'EA Sent to EOR Employee' as event,
        eag.updated_at::timestamp_tz as timestamp,
        eag.organization_id,
        eag.profile_id,
        eag.tech_id,
        object_construct(
            'Employee name', eag.employee_legal_name,
            'Employee email', eag.employee_email,
            'Employee nationality', eag.employee_nationality,
            'Employment country', eag.employment_country,
            'Deposit amount', eag.total_deposit_paid_usd,
            'Start date', eag.start_date
        ) as meta_data
    from employee_agreement as eag
    where
        eag.contract_type = 'employee'
        and eag.status = 'waiting_for_employee_sign'
)

select
    {{ dbt_utils.surrogate_key(['event', 'tech_id']) }} as unique_key,
    event,
    timestamp,
    organization_id,
    profile_id,
    tech_id,
    meta_data
from final
