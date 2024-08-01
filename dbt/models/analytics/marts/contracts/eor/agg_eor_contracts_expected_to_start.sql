{{ config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["daily", "eor"],
    on_schema_change='sync_all_columns'
) }}


with dates as (
    select
        d.date as d_date,
        d.day as d_day_number

    from {{ ref('dim_date') }} d
    where d.date between '2022-01-01' and dateadd(day, -1, current_date()) --select dates between 2021 and yesterday (in order to get full picture of previous day)
    ),

eor_contracts as (
    select
        dates.d_date,
        dates.d_day_number,
        eor_snap.eor_contract_id,
        eor_snap.contract_id,
        eor_snap.employment_country,
        c_snap.contract_oid,
        eor_snap.dbt_valid_from,
        eor_snap.dbt_valid_to,
        c_snap.dbt_valid_from,
        c_snap.dbt_valid_to,
        c_snap.status,
        c_snap.client_profile_id,
        c_snap.team_id,
        eor_snap.eor_id,
        c_snap.client_signed_at as contract_client_signed_at,
        c_snap.contractor_signed_at as contract_contractor_signed_at,
        ce_snap.client_signed_at as employee_contract_client_signed_at,
        ce_snap.contractor_signed_at as employee_contract_contract_contractor_signed_at,
        coalesce(sow_snap.late_start_date, sow_snap.start_date) as actual_start_date,
        convert_timezone(
            case c_snap.timezone -- Move case to fact_contract and read from it
                when 'Europe/Saratov' then 'Etc/GMT-4'
                when 'Africa/Casablanca' then 'Etc/GMT-1'
                when 'Europe/Saratov' then 'Etc/GMT-4'
                when 'Asia/Atyrau' then 'Etc/GMT-5'
                when 'Asia/Qostanay' then 'Etc/GMT-6'
                when 'Asia/Yangon' then 'Asia/Rangoon'
                when 'Asia/Famagusta' then 'Asia/Nicosia'
                when 'America/Nuuk' then 'America/Godthab'
                when 'America/Punta_Arenas' then 'America/Santiago'
                else ifnull(c_snap.timezone, 'UTC')
            end,
            actual_start_date
        ) as actual_start_date_converted

    from
        dates
            left join {{ ref('eor_contract_snapshot') }} eor_snap
            on eor_snap.dbt_valid_from <= dateadd(day, 1, dates.d_date) and (eor_snap.dbt_valid_to > dates.d_date or eor_snap.dbt_valid_to is null)
            left join {{ ref('contract_snapshot') }} c_snap
            on c_snap.dbt_valid_from <= dateadd(day, 1, dates.d_date) and (c_snap.dbt_valid_to > dates.d_date or c_snap.dbt_valid_to is null) and c_snap.contract_id = eor_snap.contract_id
            left join {{ ref('contract_snapshot') }} ce_snap
            on ce_snap.dbt_valid_from <= dateadd(day, 1, dates.d_date) and (ce_snap.dbt_valid_to > dates.d_date or ce_snap.dbt_valid_to is null) and ce_snap.contract_id = eor_snap.employee_contract_id
            left join {{ ref('eor_sow_snapshot') }} sow_snap
            on sow_snap.dbt_valid_from <= dateadd(day, 1, dates.d_date) and (sow_snap.dbt_valid_to > dates.d_date or sow_snap.dbt_valid_to is null) and sow_snap.eor_contract_id = eor_snap.eor_contract_id and sow_snap.status = 'active'

        where
            {{ filter_out_test_profile_id('c_snap.contractor_profile_id') }}
            and {{ filter_out_test_profile_id('c_snap.client_profile_id') }}
            and {{ filter_out_test_contract_id('c_snap.contract_id') }}
        qualify
            eor_snap.dbt_valid_from = max(eor_snap.dbt_valid_from) over (partition by eor_snap.eor_contract_id, dates.d_date)
            and c_snap.dbt_valid_from = max(c_snap.dbt_valid_from) over (partition by eor_snap.eor_contract_id, dates.d_date)
            and ce_snap.dbt_valid_from = max(ce_snap.dbt_valid_from) over (partition by eor_snap.eor_contract_id, dates.d_date)
            and sow_snap.dbt_valid_from = max(sow_snap.dbt_valid_from) over (partition by eor_snap.eor_contract_id, dates.d_date)
    ),

agg as (
    select
        ec.d_date,
        ec.d_day_number,
        o.organization_id,
        o.name as company_name,
        c.alpha_2 as alpha2_country_id,
        c.name as employment_country,
        c.deel_region as employment_region,
        c.sub_region as employment_subregion,
        eors.eor_id,
        eors.eor_type,
        eors.eor_name,

        count_if(ec.actual_start_date_converted::timestamp_ntz > ec.d_date and date_trunc(month, ec.actual_start_date_converted)::timestamp_ntz = date_trunc(month, ec.d_date)) as count_starting_month_0,
        count_if(ec.actual_start_date_converted::timestamp_ntz > ec.d_date and date_trunc(month, ec.actual_start_date_converted)::timestamp_ntz = dateadd(month, 1, date_trunc(month, ec.d_date))) as count_starting_month_1,
        count_if(ec.actual_start_date_converted::timestamp_ntz > ec.d_date and date_trunc(month, ec.actual_start_date_converted)::timestamp_ntz > dateadd(month, 1, date_trunc(month, ec.d_date))) as count_starting_month_2_and_later

    from
        eor_contracts ec
    left join {{ ref('dim_team') }} t on t.team_id = ec.team_id
    left join {{ ref('dim_organization') }} o on o.organization_id = t.organization_id
    left join {{ ref('dim_profile') }} p on p.profile_id = ec.client_profile_id
    left join {{ ref('dim_country') }} c on c.alpha_2 = ec.employment_country
    left join {{ ref('dim_eors') }} eors on eors.eor_id = ec.eor_id
    where eors.is_internal = false
        and ec.contract_client_signed_at is not null
        and ec.contract_contractor_signed_at is not null
        and ec.employee_contract_client_signed_at is not null
        and ec.employee_contract_contract_contractor_signed_at is not null
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
    order by 1, 2, 3
)

select *,

    -- Identify incremental records
    {% if is_incremental() %}
        'incremental'
    {% else %}
        'full'
    {% endif %} as build_source
from agg

    -- Filtering rows on an incremental run
    {% if is_incremental() %}
    where d_date > (select max(d_date) from {{ this }})
    {% endif %}