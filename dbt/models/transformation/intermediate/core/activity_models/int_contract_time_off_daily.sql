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
    where
        date < current_date
        and date >= '2023-01-01' --deel hr feature start date
),

time_offs as (
    select
        time_offs.created_at::date as created_date,
        time_offs.time_off_id,
        hris_profile.organization_id,
        bpt.profile_id as recipient_profile_id,
        contracts.contract_id
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        left join {{ ref('stg_deel_time_off__profiles') }} as profile
            on time_offs.recipient_profile_id = profile.time_off_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hris_profile
            on profile.hris_profile_id = hris_profile.hris_profile_oid
        left join {{ ref('int_contracts') }} as contracts
            on hris_profile.hris_profile_id = contracts.hris_profile_id
        left join {{ ref('stg_deel_public__profile') }} as bpt
            on
                hris_profile.user_id = bpt.user_id
                and bpt.profile_type != 'client'
        left join {{ ref('stg_deel_public__contract') }} as pc
            on bpt.profile_id = pc.contractor_profile_id
    qualify row_number() over (partition by time_offs.time_off_id, contracts.contract_id order by bpt.profile_type desc) = 1
    --only want one row per time off per contract
),

deel_hr_orgs as ( --getting all orgs with eor and gp contracts
    select
        aca.organization_id,
        aca.contract_id,
        aca.contract_type_main,
        count(distinct case when aca.contract_type_main = 'eor' then aca.contract_id end)
            over (partition by aca.organization_id) as count_org_eor_contracts_active,
        count(distinct case when aca.contract_type_main = 'gp' then aca.contract_id end)
            over (partition by aca.organization_id) as count_org_gp_contracts_active
    from
        {{ ref('int_contracts') }} as aca
    group by 1, 2, 3
),

contract_dates as (
    select
        dho.organization_id,
        dho.contract_id,
        dho.contract_type_main,
        date(least_ignore_nulls(c.created_at, mile.activated_at)) as custom_start_date,
        date(greatest_ignore_nulls(c.termination_end_date, coalesce(mile.deactivated_at, current_date()))) as custom_end_date
    from deel_hr_orgs as dho
        left join {{ ref('int_contracts') }} as c
            on dho.contract_id = c.contract_id
        left join {{ ref('int_contract_milestone_dates') }} as mile
            on c.contract_oid = mile.contract_oid
    where (dho.count_org_eor_contracts_active + dho.count_org_gp_contracts_active) >= 1 --time off only considers gp and eor contracts
),

timeoff_contract_date_spine as ( -- create spine using start and end dates for each contract
    select
        d.date as reporting_date,
        cd.organization_id,
        cd.contract_id,
        cd.contract_type_main,
        iff(d.date between date(aca.activated_at) and coalesce(date(aca.deactivated_at), current_date()), true, false) as is_active_on_date
    from
        date_base as d
        left join contract_dates as cd
            on d.date::date between cd.custom_start_date::date and cd.custom_end_date::date
        left join {{ ref('int_contracts') }} as aca
            on cd.contract_id = aca.contract_id
    where is_active_on_date = true
),


pre_final as (
    select
        cds.reporting_date,
        cds.contract_id,
        cds.organization_id,
        cds.contract_type_main,
        tmo.recipient_profile_id,
        count(distinct tmo1.time_off_id) as count_time_offs_received_on_date
    from timeoff_contract_date_spine as cds
        left join time_offs as tmo
            on cds.contract_id = tmo.contract_id
        left join time_offs as tmo1
            on
                cds.contract_id = tmo1.contract_id
                and cds.reporting_date = tmo1.created_date
    group by 1, 2, 3, 4, 5
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'contract_id']) }} as unique_key,
        *,
        sum(count_time_offs_received_on_date)
            over (partition by contract_id order by reporting_date range between 180 preceding and current row) > 0
            as has_time_off_activity_last_180d
    from pre_final

)

select * from final
