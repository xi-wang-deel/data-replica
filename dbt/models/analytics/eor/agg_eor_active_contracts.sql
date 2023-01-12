{{ config(
    materialized = "incremental",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["daily", "eor"],
    on_schema_change='sync_all_columns'
) }}


with dates as (
    select
        d.date as d_date,
        d.day as d_day_number,
        case
            when d.date = last_day(d.date) and date_trunc('month', d.date) != date_trunc('month', current_date()) then true
            when d.date = dateadd(day, -1, current_date()) then true
            else false
        end as is_month_last_day_or_now

    from {{ ref('dim_date') }} d

    where d.date between '2022-01-01' and dateadd(day, -1, current_date()) --select dates between 2021 and yesterday (in order to get full picture of previous day)
    ),

eor_contracts as (
    select
        dates.d_date,
        dates.d_day_number,
        dates.is_month_last_day_or_now,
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
        eor_snap.eor_id

    from
        dates
            left join {{ ref('eor_contract_snapshot') }} eor_snap
            on eor_snap.dbt_valid_from <= dateadd(day, 1, dates.d_date) and (eor_snap.dbt_valid_to > dates.d_date or eor_snap.dbt_valid_to is null)
            left join {{ ref('contract_snapshot') }} c_snap
            on c_snap.dbt_valid_from <= dateadd(day, 1, dates.d_date) and (c_snap.dbt_valid_to > dates.d_date or c_snap.dbt_valid_to is null) and c_snap.contract_id = eor_snap.contract_id
        where
            {{ filter_out_test_profile_id('c_snap.contractor_profile_id') }}
            and {{ filter_out_test_profile_id('c_snap.client_profile_id') }}
            and {{ filter_out_test_contract_id('c_snap.contract_id') }}
        qualify
            eor_snap.dbt_valid_from = max(eor_snap.dbt_valid_from) over (partition by eor_snap.eor_contract_id, dates.d_date)
            and c_snap.dbt_valid_from = max(c_snap.dbt_valid_from) over (partition by eor_snap.eor_contract_id, dates.d_date)

order by
    1
    ),

active_agg as (
    select
        ec.d_date,
        ec.d_day_number,
        ec.is_month_last_day_or_now,
        o.name as company_name,
        c.name as employment_country,
        c.deel_region as employmnet_region,
        c.sub_region as employment_subregion,
        eors.eor_type,
        eors.eor_name,
        count(*) as count_active
    from
        eor_contracts ec
    left join {{ ref('dim_team') }} t on t.team_id = ec.team_id
    left join {{ ref('dim_organization') }} o on o.organization_id = t.organization_id
    left join {{ ref('dim_profile') }} p on p.profile_id = ec.client_profile_id
    left join {{ ref('dim_country') }} c on c.alpha_2 = ec.employment_country
    left join {{ ref('dim_eors') }} eors on eors.eor_id = ec.eor_id
    where ec.status in ('in_progress', 'processing_payment')
    and eors.is_internal = false
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9
    order by 1, 2, 3
)

select *,

    -- Identify incremental records
    {% if is_incremental() %}
        'incremental'
    {% else %}
        'full'
    {% endif %} as build_source
from active_agg

    -- Filtering rows on an incremental run
    {% if is_incremental() %}
    where d_date > (select max(d_date) from {{ this }})
    {% endif %}