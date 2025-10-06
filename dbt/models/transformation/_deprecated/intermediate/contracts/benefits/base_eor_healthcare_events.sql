-- base_eor_healthcare_events.sql

{{ config(
    materialized = 'table',
    schema = 'base',
    tags = ['hourly', 'eor'],
    enabled = False
) }}

with conversion as (
    select
        conversion_month,
        from_currency,
        to_currency,
        monthly_fx_rate
    from {{ ref('int_forex_monthly') }}
),

-- HEALTHCARE OFFERED
healthcare_offered_monthly as (
    select
        eor_contract_id,
        contract_id,
        date_trunc(month, dbt_valid_from) as event_timestamp
    from {{ ref('eor_contract_snapshot') }}
    qualify
        coalesce(lag(health_insurance_offer_status) over (partition by eor_contract_id order by dbt_valid_from), 'x')
        != coalesce(health_insurance_offer_status, 'x')
        and health_insurance_offer_status = 'OFFERED'
),

first_time_offered as (
    select
        'first_offered' as event_type,
        eor_contract_id,
        contract_id,
        0 as premium_paid,
        min(event_timestamp) as event_timestamp,
        null as employee_selected_health_plan_id
    from healthcare_offered_monthly
    group by 1, 2, 3, 4, 6
),

-- ENROLLMENTS
dates as (
    select distinct date_trunc(month, date) as date_month
    from {{ ref('int_date') }}
    where date >= '2022-07-01' and date < current_date()
),

healthcare_enrollments_monthly as (
    -- TEMP - READ FROM CSV INGEST FILE
    select
        eor.contract_id,
        eor.eor_contract_id,
        csv.ingest_month as date_month,
        0 as premium_paid, -- CSV is reliable only in terms of enrollments, premiums do not match
        csv.health_plan_id as employee_selected_health_plan_id,
        csv.status as enrollment_status
    from {{ ref('healthcare_ingest_file') }} as csv
        left join {{ ref('stg_deel_public__contract') }} as fc on csv.contract_oid = fc.contract_oid
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor on fc.contract_id = eor.contract_id
    where date_month < '2022-07-01'

    union all

    select
        o.contract_id,
        o.eor_contract_id,
        dates.date_month as date_month,
        o.health_insurance_amount_realized as premium_paid,
        o.employee_selected_health_plan_id as employee_selected_health_plan_id,
        o.health_insurance_plan_status as enrollment_status
    from
        {{ ref('eor_contract_snapshot') }} as o
        inner join dates
    where
        o.deleted_at is null
        and o._fivetran_deleted = false
        and o.dbt_valid_from = (
            select max(i.dbt_valid_from)
            from {{ ref('eor_contract_snapshot') }} as i
            where o.eor_contract_id = i.eor_contract_id and i.dbt_valid_from <= last_day(dates.date_month)::timestamp
        )
        and o.health_insurance_last_ingest_at between dates.date_month and last_day(dates.date_month)
        --and dates.date_month < '2023-01-01'
        --deprecated and moved to public.eor_contract_benefits from '2023-01-09'

    union all

    select
        ec.contract_id,
        ecb.eor_contract_id,
        dates.date_month as date_month,
        ecb.final_employee_contribution as premium_paid,
        ecb.employee_selected_plan_id as employee_selected_health_plan_id,
        ecb.status as enrollment_status
    from
        transformation.deel_public.eor_contract_benefits_snapshot as ecb  -- adding hardcoded refs as snapshot is disabled
        -- first created_at field on '2023-01-09'
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on ecb.eor_contract_id = ec.eor_contract_id
        left join {{ ref('stg_deel_public__provider_plans') }} as pp
            on ecb.client_selected_plan_id = pp.provider_plan_id
        left join {{ ref('stg_deel_public__benefit_providers') }} as bp
            on pp.benefit_provider_id = bp.benefit_provider_id
        left join {{ ref('stg_deel_benefits__benefits') }} as ben
            on bp.benefit_id = ben.benefit_id
        inner join dates
    where
        ecb.deleted_at is null
        and ben.benefit_id = 1  -- 1 is healthcare, 2 is pension
        and ecb._fivetran_deleted = false
        and ecb.dbt_valid_from = (
            select max(i.dbt_valid_from)
            from transformation.deel_public.eor_contract_benefits_snapshot as i -- adding hardcoded refs as snapshot is disabled
            where ecb.eor_contract_id = i.eor_contract_id and i.dbt_valid_from <= last_day(dates.date_month)::timestamp
        )
        and ecb.last_ingest_at between dates.date_month and last_day(dates.date_month)
        --and dates.date_month >= '2023-01-01'
),

new_health_enrolments as (
    select
        'first_enrolment' as event_type,
        eor_contract_id,
        contract_id,
        premium_paid,
        date_month as event_timestamp,
        employee_selected_health_plan_id
    from
        healthcare_enrollments_monthly
    qualify
        eor_contract_id is not null
        and enrollment_status in ('SIGNED_UP', 'ENROLLED')
        and (
            lag(eor_contract_id) over (partition by eor_contract_id order by date_month) is null
            or lag(event_timestamp) over (partition by eor_contract_id order by date_month) != add_months(event_timestamp, -1)
        )
),

ongoing_enrolments as (
    select
        'ongoing_enrolment' as event_type,
        eor_contract_id,
        contract_id,
        premium_paid,
        date_month as event_timestamp,
        employee_selected_health_plan_id
    from
        healthcare_enrollments_monthly
    qualify
        eor_contract_id is not null
        and enrollment_status in ('SIGNED_UP', 'ENROLLED')
        and lag(eor_contract_id) over (partition by eor_contract_id order by date_month) is not null
        and lag(event_timestamp) over (partition by eor_contract_id order by date_month) = add_months(event_timestamp, -1)
        and coalesce(lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by date_month), 0)
        = coalesce(employee_selected_health_plan_id, 0)
),

change_of_enrolment as (
    select
        'change_of_enrolment' as event_type,
        eor_contract_id,
        contract_id,
        premium_paid,
        date_month as event_timestamp,
        employee_selected_health_plan_id
    from
        healthcare_enrollments_monthly
    qualify
        eor_contract_id is not null
        and enrollment_status in ('SIGNED_UP', 'ENROLLED')
        and lag(eor_contract_id) over (partition by eor_contract_id order by date_month) is not null
        and lag(event_timestamp) over (partition by eor_contract_id order by date_month) = add_months(event_timestamp, -1)
        and coalesce(lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by date_month), 0)
        != coalesce(employee_selected_health_plan_id, 0)
),

-- TERMINATIONS

healthcare_opted_out_monthly as (
    select distinct
        eor_contract_id,
        contract_id,
        date_trunc(month, dbt_valid_from) as event_timestamp
    from {{ ref('eor_contract_snapshot') }}
    where health_insurance_plan_status = 'OPTED_OUT'
),

all_terminations as (
    select
        eor_contract_id,
        contract_id,
        add_months(date_month, 1) as event_timestamp
    from
        healthcare_enrollments_monthly
    qualify
        eor_contract_id is not null
        and (
            lag(eor_contract_id) over (partition by eor_contract_id order by date_month desc) is null
            or lag(event_timestamp) over (partition by eor_contract_id order by date_month desc) != add_months(event_timestamp, 1)
        )
        and add_months(date_month, 1) <= max(date_month) over ()
),

contract_termination as (
    select
        'contract_termination' as event_type,
        nt.eor_contract_id,
        nt.contract_id,
        0 as premium_paid,
        nt.event_timestamp,
        null as employee_selected_health_plan_id
    from
        all_terminations as nt
        left join healthcare_opted_out_monthly as opt_out
            on nt.eor_contract_id = opt_out.eor_contract_id and nt.event_timestamp = opt_out.event_timestamp
    where opt_out.eor_contract_id is null
),

opted_out_termination as (
    select
        'opted_out_termination' as event_type,
        nt.eor_contract_id,
        nt.contract_id,
        0 as premium_paid,
        nt.event_timestamp,
        null as employee_selected_health_plan_id
    from
        all_terminations as nt
        left join healthcare_opted_out_monthly as opt_out
            on nt.eor_contract_id = opt_out.eor_contract_id and nt.event_timestamp = opt_out.event_timestamp
    where opt_out.eor_contract_id is not null
),

merged as (
    select * from new_health_enrolments
    union all
    select * from ongoing_enrolments
    union all
    select * from change_of_enrolment
    union all
    select * from contract_termination
    union all
    select * from opted_out_termination
    union all
    select * from first_time_offered
),

union_2022_to_2023 as (

-- due to benefits schema change, we need to union two different datasets together

    select distinct
        {{ dbt_utils.generate_surrogate_key(['merged.event_type', 'merged.eor_contract_id', 'merged.event_timestamp']) }} as unique_key,
        merged.event_type,
        merged.eor_contract_id,
        merged.contract_id,
        hprov.name,
        merged.event_timestamp,
        merged.premium_paid,
        merged.premium_paid / fx.monthly_fx_rate as premium_paid_usd,
        merged.employee_selected_health_plan_id,
        case
            when merged.event_timestamp >= '2021-08-01' and merged.event_timestamp <= '2022-12-31' and hprov.name = 'Canada life' and fc.country = 'CA' then merged.premium_paid / fx.monthly_fx_rate * 0.1 --Sterling - Canada
            when
                merged.event_timestamp >= '2021-08-01' and merged.event_timestamp <= '2022-12-31' and hprov.name = 'ManuLife' and fc.country = 'CA'
                then merged.premium_paid / fx.monthly_fx_rate * 0.1
            when merged.event_timestamp >= '2021-08-01' and merged.event_timestamp <= '2022-12-31' and hprov.name ilike '%unisure%' then merged.premium_paid / fx.monthly_fx_rate * 0.05 --Unisure - Global
            when merged.event_timestamp >= '2022-02-01' and merged.event_timestamp <= '2022-12-31' and hprov.name = 'Interesse' and fc.country = 'MX' then merged.premium_paid / fx.monthly_fx_rate * 0.1 --Interesse - Mexico

            when merged.event_timestamp >= '2022-09-01' and merged.event_timestamp <= '2022-12-31' and fc.country = 'PL' then merged.premium_paid / fx.monthly_fx_rate * 0.05 --Mentor - Poland
            when merged.event_timestamp >= '2022-08-01' and merged.event_timestamp <= '2022-12-31' and fc.country = 'PH' then merged.premium_paid / fx.monthly_fx_rate * 0.05 --Lacson & Lacson - Philippines
            when merged.event_timestamp >= '2022-08-01' and merged.event_timestamp <= '2022-12-31' and fc.country = 'PT' then merged.premium_paid / fx.monthly_fx_rate * 0.015 --Median - Portugal
            else 0
        end as revenue_premium_share_usd
    from merged
        left join {{ ref('stg_deel_public__contract') }} as fc
            on merged.contract_id = fc.contract_id
        left join conversion as fx
            on
                fc.currency = fx.to_currency
                and date_trunc(month, merged.event_timestamp) = fx.conversion_month
        left join {{ ref('dim_health_plan') }} as hp
            on merged.employee_selected_health_plan_id = hp.health_plan_id
        left join {{ ref('dim_health_plan_groups') }} as hpg
            on hp.health_plan_group_id = hpg.health_plan_group_id
        left join {{ ref('dim_health_provider') }} as hprov
            on hpg.health_provider_id = hprov.health_provider_id
    where merged.event_timestamp <= '2022-12-31'

    union all

    select distinct
        {{ dbt_utils.generate_surrogate_key(['merged.event_type', 'merged.eor_contract_id', 'merged.event_timestamp']) }} as unique_key,
        merged.event_type,
        merged.eor_contract_id,
        merged.contract_id,
        hprov.name,
        merged.event_timestamp,
        merged.premium_paid,
        merged.premium_paid / fx.monthly_fx_rate as premium_paid_usd,
        merged.employee_selected_health_plan_id,
        case
            when merged.event_timestamp >= '2023-01-01' and hprov.name = 'Canada life' and fc.country = 'CA' then merged.premium_paid / fx.monthly_fx_rate * 0.1 --Sterling - Canada
            when
                merged.event_timestamp >= '2023-01-01' and hprov.name = 'ManuLife' and fc.country = 'CA'
                then merged.premium_paid / fx.monthly_fx_rate * 0.1
            when merged.event_timestamp >= '2023-01-01' and hprov.name ilike '%unisure%' then merged.premium_paid / fx.monthly_fx_rate * 0.05 --Unisure - Global
            when merged.event_timestamp >= '2023-01-01' and hprov.name = 'Interesse' and fc.country = 'MX' then merged.premium_paid / fx.monthly_fx_rate * 0.1 --Interesse - Mexico

            when merged.event_timestamp >= '2023-01-01' and fc.country = 'PL' then merged.premium_paid / fx.monthly_fx_rate * 0.05 --Mentor - Poland
            when merged.event_timestamp >= '2023-01-01' and fc.country = 'PH' then merged.premium_paid / fx.monthly_fx_rate * 0.05 --Lacson & Lacson - Philippines
            when merged.event_timestamp >= '2023-01-01' and fc.country = 'PT' then merged.premium_paid / fx.monthly_fx_rate * 0.015 --Median - Portugal
            else 0
        end as revenue_premium_share_usd
    from merged
        left join {{ ref('stg_deel_public__contract') }} as fc
            on merged.contract_id = fc.contract_id
        left join conversion as fx
            on
                fc.currency = fx.to_currency
                and date_trunc(month, merged.event_timestamp) = fx.conversion_month
        left join {{ ref('stg_deel_public__provider_plans') }} as hp
            on merged.employee_selected_health_plan_id = hp.provider_plan_id
        left join {{ ref('stg_deel_public__benefit_providers') }} as hprov
            on hp.benefit_provider_id = hprov.benefit_provider_id
    where merged.event_timestamp >= '2023-01-01'

)

select *
from union_2022_to_2023
