-- int_deel_hr__hris_organization_demographics_daily.sql

{{ config(
    materialized = 'table',
    unique_key = ['date,organization_id'],
    schema = 'deel_hr',
    tags = ['hourly']
) }}


with date_base as ( -- import date values for date spine
    select date
    from {{ ref('int_date') }}
    --only dates after feature implementation
    where date between '2024-07-22' and current_date()
),

org_start_date as (
    select
        organization_id,
        min(created_at)::date as start_date

    from {{ ref('stg_deel_hr__hris_organization_demographic_configs') }}
    group by 1
),

org_dates as (
    select
        org_start_date.organization_id,
        date_base.date
    from org_start_date
        left join date_base
            on org_start_date.start_date < date_base.date
),

--how come there are records prior to field enablement?
hris_profile_demographics as (
    select
        created_at::date as date,
        organization_id,
        count(unique_record_id)
            as count_demographic_fields_filled_on_date
    from {{ ref('int_deel_hr__hris_profile_demographics') }}
    group by 1, 2
),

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


    group by 1, 2

),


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
        ) as count_demographic_fields_filled_to_date
    from enabled_demographics as ed
        left join hris_profile_demographics as hpd
            on ed.date = hpd.date and ed.organization_id = hpd.organization_id
)

select *
from final
