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
        is_internal,
        work_hours_per_week
    from {{ ref('int_eor_contracts') }}
    qualify row_number() over (partition by worker_profile_id order by is_active_now desc, created_at desc) = 1

),

time_off_requests as (
    select
        time_off.contract_oid,
        time_off.recipient_profile_id,
        time_off.organization_id,
        time_off.start_date,
        time_off.end_date,
        time_off.time_off_type,
        sum(tod.amount) as sum_time_off_amount
    from {{ ref('time_off_requests') }} as time_off
        inner join {{ ref('stg_deel_time_off__time_off_dailies') }} as tod
            on time_off.time_off_id = tod.time_off_id
    where
        time_off.status in ('USED', 'APPROVED')
        and lower(time_off.time_off_type) in ('maternity leave - nl', 'sick leave - nl')
    group by all
),

final as (
    select
        eor.eor_legal_entity_id as "Werkgever_code",
        coalesce(tor.contract_oid, eor.contract_oid) as "Werknemer_code",
        case
            when lower(tor.time_off_type) = 'sick leave - nl' then 'Z'
            when lower(tor.time_off_type) = 'maternity leave - nl' then 'ZWA'
        end as "Verzuimsoort",
        tor.start_date as "Eerste_verzuimdag",
        tor.end_date as "Laatste_verzuimdag",
        ' ' as "Startdatum_trajectverloop",
        case
            when lower(tor.time_off_type) = 'sick leave - nl' then 'Sick'
        end as "Verzuimoorzaak_code",
        -- Fields to assist in debugging and understanding the calculations for verzuimpercentage
        -- Calculated as the percentage of leave taken relative to the total possible work hours during the leave period:
        -- 1. Calculate the total leave hours taken: tor.sum_time_off_amount * avg_hours_per_workday (work_hours_per_week / 5).
        -- 2. Calculate the total possible work hours during the leave period: werkdagen_verzuim * avg_hours_per_workday.
        -- 3. Divide the leave hours by the possible work hours and multiply by 100 to get the percentage.
        -- 4. Use NULLIF to avoid division by zero.
        round(
            (tor.sum_time_off_amount * (eor.work_hours_per_week / 5))
            / nullif(
                (
                    ({{ datediff_hours_excluding_weekends('tor.start_date::timestamp_ntz', 'tor.end_date::timestamp_ntz') }} / 24 + 1)
                    * (eor.work_hours_per_week / 5)
                ),
                0
            ) * 100)
            as "Verzuimpercentage",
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

    from time_off_requests as tor
        left join eor_contracts as eor
            on
                tor.contract_oid = eor.contract_oid
                or tor.recipient_profile_id = eor.employee_profile_id
        left join {{ ref('base_organization') }} as do
            on tor.organization_id = do.organization_id
    where
        eor.employment_country = 'NL'
        and eor.has_termination_details = false
        and eor.is_internal = false
        -- and tor.start_date >= current_date() - interval '30 days'
)

select *
from final
