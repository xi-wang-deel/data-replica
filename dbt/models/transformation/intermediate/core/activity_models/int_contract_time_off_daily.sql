-- int_contract_time_off_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as (
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
    where date <= current_date()
),

time_offs as (
    select
        time_offs.id as time_off_id,
        contracts.contract_id,
        time_offs.status,
        time_offs.updated_at::date as time_off_date
    from {{ ref('deel_time_off__time_offs_snapshot') }} as time_offs
        inner join {{ ref('stg_deel_time_off__profiles') }} as profile
            on time_offs.requester_profile_id = profile.time_off_profile_id
        inner join {{ ref('stg_deel_public__hris_profiles') }} as hris_profile
            on profile.hris_profile_id = hris_profile.hris_profile_oid
        inner join {{ ref('int_contracts') }} as contracts
            on hris_profile.hris_profile_id = contracts.hris_profile_id
    group by all
    -- only want one row per day per time off activity
    qualify row_number() over (partition by contracts.contract_id order by time_offs.updated_at::date desc) = 1
),

contract_dates as (
    select
        c.contract_id,
        date(least_ignore_nulls(c.created_at, mile.activated_at)) as custom_start_date,
        date(greatest_ignore_nulls(c.termination_end_date, coalesce(mile.deactivated_at, current_date()))) as custom_end_date
    from {{ ref('int_contracts') }} as c
        left join {{ ref('int_contract_milestone_dates') }} as mile
            on c.contract_oid = mile.contract_oid
    where
        c.contract_type_main is not null
        and c.contract_id in (
            select contract_id
            from time_offs
        )
),

timeoff_contract_date_spine as ( -- create spine using start and end dates for each contract
    select
        d.date as reporting_date,
        cd.contract_id
    from
        date_base as d
        inner join contract_dates as cd
            on d.date::date between cd.custom_start_date::date and cd.custom_end_date::date
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['cds.reporting_date', 'cds.contract_id']) }} as unique_key,
        cds.reporting_date,
        cds.contract_id,
        count(tmo.time_off_id)
            over (partition by cds.contract_id order by cds.reporting_date range between 90 preceding and current row) > 0
            as has_time_off_activity_last_90d
    from timeoff_contract_date_spine as cds
        left join time_offs as tmo
            on cds.contract_id = tmo.contract_id
)

select *
from final
