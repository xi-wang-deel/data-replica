-- eor_time_off_requests_nl.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "time_offs",
    tags = ['hourly', 'eor']
) }}

with eor_contracts as (

    select
        worker_profile_id as employee_profile_id,
        contract_oid,
        worker_name as employee_legal_name,
        employment_country,
        has_termination_details
    from {{ ref('int_eor_contracts') }}
    qualify row_number() over (partition by worker_profile_id order by is_active_now desc, created_at desc) = 1

),

final as (
    select
        tor.time_off_id,
        tor.created_at as time_off_created_at,
        eor.contract_oid,
        eor.employee_legal_name,
        eor.employment_country,
        tor.time_off_type,
        tor.time_off_description,
        tor.start_date as time_off_start_date,
        tor.end_date as time_off_end_date,
        tor.time_off_request_amount,
        tor.status as time_off_status,
        tor.approved_at as approved_at_date,
        do.poc_email,
        timediff('days', tor.created_at, tor.approved_at) as days_to_approve_request

    from {{ ref('time_off_requests') }} as tor
        left join eor_contracts as eor
            on tor.requestor_profile_id = eor.employee_profile_id
        left join {{ ref('base_organization') }} as do
            on tor.organization_id = do.organization_id
    where
        tor.time_off_type in ('Maternity leave - NL', 'Sick Leave - NL', 'Sick leave - NL')
        and tor.start_date >= current_date() - interval '30 days'
        and eor.employment_country = 'NL'
        and eor.has_termination_details = false

)

select *
from final
