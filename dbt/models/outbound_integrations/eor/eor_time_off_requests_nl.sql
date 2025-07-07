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
        payroll_legal_entity_id as eor_legal_entity_id,
        contract_oid,
        employment_country,
        has_termination_details,
        is_internal
    from {{ ref('int_eor_contracts') }}
    qualify row_number() over (partition by worker_profile_id order by is_active_now desc, created_at desc) = 1

),

final as (
    select
        eor.eor_legal_entity_id as "Werkgever_code",
        coalesce(tor.contract_oid, eor.contract_oid) as "Werknemer_code",
        case
            when tor.time_off_type = 'Sick leave - NL' then 'Z'
            when tor.time_off_type = 'Maternity leave - NL' then 'ZWA'
        end as "Verzuimsoort",
        tor.start_date as "Eerste_verzuimdag",
        tor.end_date as "Laatste_verzuimdag",
        ' ' as "Startdatum_trajectverloop",
        case
            when tor.time_off_type = 'Sick leave - NL' then 'Sick'
            else tor.time_off_description
        end as "Verzuimoorzaak_code",
        '' as "Verzuimpercentage",
        '' as "Vangnet_indicatie",
        '' as "Vermoedelijke_bevallingsdatum",
        '' as "Feitelijke_bevallingsdatum",
        '' as "Verblijfadres_omschrijving",
        '' as "Verblijfadres_straat",
        '' as "Verblijfadres_huisnr",
        '' as "Verblijfadres_huisnrtoev",
        '' as "Verblijfadres_postcode",
        '' as "Verblijfadres_plaats",
        '' as "Verblijfadres_telefoon"

    from {{ ref('time_off_requests') }} as tor
        left join eor_contracts as eor
            on
                tor.contract_oid = eor.contract_oid
                or tor.recipient_profile_id = eor.employee_profile_id
        left join {{ ref('base_organization') }} as do
            on tor.organization_id = do.organization_id
    where
        tor.time_off_type in ('Maternity leave - NL', 'Sick Leave - NL', 'Sick leave - NL')
        and tor.start_date >= current_date() - interval '30 days'
        and eor.employment_country = 'NL'
        and eor.has_termination_details = false
        and tor.status in ('USED', 'REQUESTED', 'APPROVED')
        and eor.is_internal = false

)

select *
from final
