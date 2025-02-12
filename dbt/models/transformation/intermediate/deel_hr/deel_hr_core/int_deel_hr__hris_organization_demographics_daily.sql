-- int_deel_hr__hris_organization_demographics_daily.sql

{{ config(
    materialized = 'table',
    unique_key = ['date,organization_id'],
    schema = 'deel_hr',
    tags = ['hourly']
) }}


with


-- 1. preparatory tables

date_base as ( -- import date values for date spine
    select date
    from {{ ref('int_date') }}
    --only dates after feature implementation
    where date between '2024-07-22' and current_date()
),

countries as (

    select alpha_2
    from {{ ref('stg_seeds_countries') }}

),

direct_employees as (

    select hris_profile_id
    from {{ ref('int_hris_profiles') }}
    where not is_app_experience_lightweight

),

hris_direct_employees_per_country as (
    -- calculating the number of hris direct employees active per organization by date and country
    select
        contracts_activity.organization_id as organization_id,
        contracts_activity.date as date,
        iccm.contract_country as country_code,
        count(distinct contracts_activity.hris_profile_id) as count_direct_employees
    from {{ ref('int_contract_activity_daily') }} as contracts_activity
        inner join direct_employees as hp
            on contracts_activity.hris_profile_id = hp.hris_profile_id
        --remove following join after monday 17 dec 24
        left join {{ ref('int_contract_country_mapping') }} as iccm
            on contracts_activity.contract_id = iccm.contract_id
    where
        contracts_activity.is_active_on_date = true
    group by contracts_activity.organization_id, iccm.contract_country, contracts_activity.date

),

org_start_date as (

    select
        organization_id,
        min(created_at)::date as start_date

    from {{ ref('stg_deel_hr__hris_organization_demographic_configs') }}
    group by organization_id

),

org_dates as (

    select
        org_start_date.organization_id,
        date_base.date
    from org_start_date
        left join date_base
            on org_start_date.start_date < date_base.date

),

-- 2. Demographic fields filled
hris_profile_demographics as (

    select
        created_at::date as date,
        organization_id,
        count(unique_record_id)
            as count_demographic_fields_filled_on_date,
        count(case when demographic_option_type = 'GENDER' then unique_record_id end)
            as count_gender_fields_filled_on_date,
        count(case when demographic_option_type = 'ETHNICITY' then unique_record_id end)
            as count_ethnicity_fields_filled_on_date
    from {{ ref('int_deel_hr__hris_profile_demographics') }}
    group by date, organization_id

),

-- 3. Demographic fields enabled
enabled_demographics as (

    select
        od.date,
        od.organization_id,
        count(
            distinct
            case
                when configs.is_enabled and od.date > configs.created_at
                    then configs.hris_organization_demographic_config_id
            end)
            as count_demographic_fields_enabled_to_date,
        count(
            distinct
            case
                when not configs.is_enabled and od.date > configs.created_at
                    then configs.hris_organization_demographic_config_id
            end)
            as count_demographic_fields_disabled_to_date

    from org_dates as od
        left join {{ ref('stg_deel_hr__hris_organization_demographic_configs') }} as configs
            on od.organization_id = configs.organization_id


    group by od.date, od.organization_id

),

-- 4. Workers entitled to fill demographic fields
-- Step a. create org-country dim
demo_fields_cross_join_countries as (

    select
        dhogdc.hris_organization_demographic_config_id,
        dhogdc.organization_id,
        dhogdc.demographic_option_type,
        countries.alpha_2 as country_code,
        dhogdc.is_enabled,
        dhogdc.is_all_selected,
        dhogdc.created_at::date as enabled_at,
        iff(dhogdc.is_enabled, current_date, dhogdc.updated_at)::date as disabled_at
    from {{ ref('stg_deel_hr__hris_organization_demographic_configs') }} as dhogdc
        cross join countries

),

-- Step b. Get if org-country combination is enabled for each demo field
demo_fields_included_countries as (

    select
        dfcjc.hris_organization_demographic_config_id,
        dfcjc.organization_id,
        dfcjc.demographic_option_type,
        dfcjc.country_code,
        dfcjc.is_enabled,
        dfcjc.is_all_selected,
        countries.country_status,
        dfcjc.enabled_at,
        dfcjc.disabled_at
    from demo_fields_cross_join_countries as dfcjc
        left join {{ ref('stg_deel_hr__hris_organization_demographic_config_countries') }} as countries
            on
                dfcjc.hris_organization_demographic_config_id = countries.hris_organization_demographic_config_id
                and dfcjc.country_code = countries.country_code
    where
        (not dfcjc.is_all_selected and countries.country_status = 'INCLUDE')
        or (dfcjc.is_all_selected and (countries.country_status <> 'EXCLUDE' or countries.country_status is null))

),

-- Step c. Join org-country with each org's active workers per country, daily
demo_fiels_eligible_workers as (

    select
        dfic.organization_id,
        hdepc.date,
        sum(hdepc.count_direct_employees) as count_workers_eligible_for_demographic_fields,
        sum(case when dfic.demographic_option_type = 'GENDER' then hdepc.count_direct_employees end) as count_workers_eligible_for_gender_field,
        sum(case when dfic.demographic_option_type = 'ETHNICITY' then hdepc.count_direct_employees end) as count_workers_eligible_for_ethnicity_field
    from demo_fields_included_countries as dfic
        inner join hris_direct_employees_per_country as hdepc
            on
                dfic.organization_id = hdepc.organization_id
                and dfic.country_code = hdepc.country_code
                and hdepc.date between dfic.enabled_at and dfic.disabled_at
    group by hdepc.date, dfic.organization_id

),

-- 5. Join all tables together
final as (

    select
        {{ dbt_utils.generate_surrogate_key(['ed.date',
        'ed.organization_id']) }} as unique_key,
        ed.date,
        ed.organization_id,
        ed.count_demographic_fields_enabled_to_date,
        ed.count_demographic_fields_disabled_to_date,
        coalesce(hpd.count_demographic_fields_filled_on_date, 0)
            as count_demographic_fields_filled_on_date,
        sum(hpd.count_demographic_fields_filled_on_date) over (
            partition by ed.organization_id
            order by ed.date
        ) as count_demographic_fields_filled_to_date,
        dfew.count_workers_eligible_for_demographic_fields,
        sum(hpd.count_gender_fields_filled_on_date) over (
            partition by ed.organization_id
            order by ed.date
        ) as count_gender_fields_filled_to_date,
        dfew.count_workers_eligible_for_gender_field,
        sum(hpd.count_ethnicity_fields_filled_on_date) over (
            partition by ed.organization_id
            order by ed.date
        ) as count_ethnicity_fields_filled_to_date,
        dfew.count_workers_eligible_for_ethnicity_field

    from enabled_demographics as ed
        left join hris_profile_demographics as hpd
            on ed.date = hpd.date and ed.organization_id = hpd.organization_id
        left join demo_fiels_eligible_workers as dfew
            on ed.date = dfew.date and ed.organization_id = dfew.organization_id
)

select *
from final
