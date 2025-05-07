-- int_ba_benefit_enrollment_history

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['daily', 'eor']
) }}


with fx_conversion as (
    select
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where
        conversion_date::date = current_date - interval '1 day'
        and from_currency = 'USD'
),

months as (

    select distinct date_trunc(month, date) as month
    from {{ ref('int_date') }}
    where date between '2023-08-01' and current_date

),

benefits_snapshots as (

    select
        cb_snap.id as ba_contract_benefit_id,
        cb_snap.selected_benefit_provider_id,
        date_trunc(month, cb_snap.dbt_updated_at) as month,
        cb_snap.contract_id,
        cb_snap.contract_type,
        cb_snap.employee_period_contribution, -- Column ideally not needed, but kept for cross-checking purposes
        cb_snap.employee_total_contribution as total_period_contribution, -- Actual column used for contribution calculations
        cb_snap.client_total_contribution, -- Needed to calculate an exception for US data on Feb 2024
        cb_snap.dbt_updated_at,
        coalesce(cb_snap.dbt_valid_to, date_trunc(month, current_date)) as dbt_valid_to,
        case -- For status, follow the custom logic enforced in stg_deel_public__ba_contract_benefits. Modify for snapshot purposes
            when
                cb_snap.status not in ('OPTED_OUT_PENDING_PROCESS', 'OPTED_OUT', 'EXPIRED')
                and (
                    cb_snap.ended_at < cb_snap.dbt_updated_at
                    or cb_snap.deleted_at < cb_snap.dbt_updated_at
                ) then 'NOT_ENROLLED'
            else cb_snap.status
        end as status,
        cb_snap.ended_at,
        cb_snap.deleted_at,
        cb_stg.effective_to
    from {{ ref('deel_public__ba_contract_benefits_snapshot') }} as cb_snap
        left join {{ ref('stg_deel_public__ba_contract_benefits') }} as cb_stg
            on cb_snap.id = cb_stg.ba_contract_benefit_id
    where not cb_snap._fivetran_deleted

),

unique_benefits as (

    select distinct ba_contract_benefit_id
    from benefits_snapshots

),

month_benefit_combos as (

    select distinct
        months.month,
        unique_benefits.ba_contract_benefit_id
    from months, unique_benefits

),

-- Estimate each enrollment date as the first snapshot wherein the benefit appeared as ENROLLED
enrolled_at_estimates as (

    select
        ba_contract_benefit_id,
        min(case when status = 'ENROLLED' then dbt_updated_at end) as estimated_enrolled_at,
        least(
            min(coalesce(deleted_at, '2100-01-01')),
            min(coalesce(ended_at, '2100-01-01')),
            max(coalesce(effective_to, '2100-01-01')) -- Use max to account for cases where the latest record is still active, i.e. effective_to is null
        ) as ended_at
    from benefits_snapshots
    group by 1

),

-- Consider benefits enrolled on a particular month if:
-- status = 'ENROLLLED' for at least one snapshot in that month, and
-- The benefit was not deleted/ended within 1 month of having been enrolled
-- Note: Doesn't handle the following edge-case:
-- Contract was enrolled on month 1, then unenrolled at the tail-end of month 2
-- Should contract still count as enrolled for month 2?
enrolled_months as (

    select distinct
        date_trunc(month, snap.dbt_updated_at) as month,
        snap.ba_contract_benefit_id,
        e.estimated_enrolled_at,
        e.ended_at
    from benefits_snapshots as snap
        left join enrolled_at_estimates as e
            on snap.ba_contract_benefit_id = e.ba_contract_benefit_id
    where
        snap.status = 'ENROLLED'
        and datediff(month, e.estimated_enrolled_at, e.ended_at) >= 1

),

monthly_snapshots as (

    select
        ba_contract_benefit_id,
        selected_benefit_provider_id,
        month,
        contract_id,
        contract_type,
        employee_period_contribution,
        total_period_contribution,
        client_total_contribution,
        dbt_updated_at,
        ended_at,
        deleted_at,
        dbt_valid_to,
        effective_to,
        status
    from benefits_snapshots
    where dbt_updated_at < date_trunc(month, current_date)
    qualify
        row_number()
            over (partition by ba_contract_benefit_id, date_trunc(month, dbt_updated_at) order by dbt_updated_at desc)
        = 1

    union all

    select
        ba_contract_benefit_id,
        employee_selected_provider_id as selected_benefit_provider_id,
        date_trunc(month, current_date) as month,
        contract_id,
        contract_type,
        employee_period_contribution,
        employee_total_contribution as total_period_contribution,
        client_total_contribution,
        current_timestamp as dbt_updated_at,
        ended_at,
        deleted_at,
        '2100-01-01' as dbt_valid_to,
        '2100-01-01' as effective_to,
        status
    from {{ ref('int_ba_benefits') }}

),

-- Use this to fill the last non-null value per benefit
last_value_keys as (

    select
        m.month,
        m.ba_contract_benefit_id,
        last_value(s.month ignore nulls)
            over (partition by m.ba_contract_benefit_id order by m.month rows between unbounded preceding and current row)
            as month_join_key,
        last_value(s.ba_contract_benefit_id ignore nulls)
            over (partition by m.ba_contract_benefit_id order by m.month rows between unbounded preceding and current row)
            as id_join_key
    from month_benefit_combos as m
        left join monthly_snapshots as s
            on
                m.month = s.month
                and m.ba_contract_benefit_id = s.ba_contract_benefit_id

),

ba_benefit_providers as (

    select
        p.ba_benefit_provider_id,
        p.benefit_id,
        p.benefit_type,
        replace(upper(b.name), ' ', '_') as benefit_name,
        p.benefit_provider_name
    from {{ ref('stg_deel_public__ba_benefit_providers') }} as p
        left join {{ ref('stg_deel_public__benefits') }} as b
            on p.benefit_id = b.benefit_id

),

monthly_active_contracts as (

    select distinct
        date_trunc(month, date) as month,
        contract_id
    from {{ ref('int_contract_activity_daily') }}
    where is_active_on_date = true

),

final as (

    select distinct
        k.month,
        k.ba_contract_benefit_id,
        m.selected_benefit_provider_id,
        m.contract_id,
        c.contract_oid,
        convert_timezone('UTC', c.timezone, c.completed_at::timestamp_ntz) as contract_end_at_estimated,
        case
            when day(contract_end_at_estimated) != 1 then contract_end_at_estimated

            -- When the Contract End date is on the 1st of the month but the anticipated end date is the last day of the
            -- previous month, use the latter. This assures no monthly history is present for the current month.
            when datediff(day, c.completion_date, contract_end_at_estimated) = 1 then c.completion_date
            when
                datediff(day, eor.end_date, contract_end_at_estimated) = 1
                then eor.end_date
            else contract_end_at_estimated
        end as contract_end_at,
        e.estimated_enrolled_at,
        m.contract_type,
        case -- Specific modifications to Status
            when contract_end_at < k.month then 'NOT_ENROLLED' -- If contract is terminated, NOT_ENROLLED
            when
                m.status not in ('OPTED_OUT_PENDING_PROCESS', 'OPTED_OUT', 'EXPIRED')
                and (
                    convert_timezone('UTC', c.timezone, m.ended_at::timestamp_ntz) < k.month
                    or convert_timezone('UTC', c.timezone, m.deleted_at::timestamp_ntz) < k.month
                    or convert_timezone('UTC', c.timezone, m.effective_to::timestamp_ntz) < k.month
                ) then 'NOT_ENROLLED'
            when e.ba_contract_benefit_id is not null then 'ENROLLED' -- If contract has at least an enrolled snapshot that month
            else m.status
        end as status_final,
        c.country,
        c.currency,
        iff(
            eor.eor_contract_id is not null or m.contract_type = 'EOR',
            b.benefit_name,
            b.benefit_type
        ) as benefit_type_final,
        b.ba_benefit_provider_id,
        b.benefit_provider_name,
        csm.provider_id is not null as is_offered,
        act.contract_id is not null as is_active,
        m.employee_period_contribution,
        m.client_total_contribution,
        case -- Exception: For US clients on Feb 2024, total contribution = total_period_contribution + client_total_contribution
            when
                b.benefit_provider_name = 'UnitedHealthcare' and c.country = 'US' and k.month = '2024-02-01'
                then m.total_period_contribution + m.client_total_contribution
            else m.total_period_contribution
        end as total_period_contribution_final,
        total_period_contribution_final / fx.fx_rate as total_period_contribution_usd,
        p.premium_percent,
        iff(status_final = 'ENROLLED', total_period_contribution_final * p.premium_percent, null) as revenue_share_amount,
        revenue_share_amount / fx.fx_rate as revenue_share_amount_usd
    from last_value_keys as k
        left join monthly_snapshots as m
            on
                k.month_join_key = m.month
                and k.id_join_key = m.ba_contract_benefit_id
        left join enrolled_months as e
            on
                k.month = e.month
                and k.ba_contract_benefit_id = e.ba_contract_benefit_id
        left join {{ ref('stg_deel_public__ba_contract_benefit_offerings') }} as csm
            on m.ba_contract_benefit_id = csm.ba_contract_benefit_id
        left join ba_benefit_providers as b
            on coalesce(m.selected_benefit_provider_id, csm.provider_id) = b.ba_benefit_provider_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on m.contract_id = c.contract_id
        left join {{ ref('int_eor_contracts') }} as eor
            on m.contract_id = eor.contract_id
        left join monthly_active_contracts as act
            on
                m.contract_id = act.contract_id
                and k.month = act.month
        left join {{ ref('benefits_premiums') }} as p
            on
                b.benefit_provider_name = p.benefit_provider_name
                and benefit_type_final = p.benefit_type
                and (p.country_code = 'GLOBAL' or c.country = p.country_code)
        left join fx_conversion as fx
            on c.currency = fx.to_currency
    --     where k.month between coalesce(p.premium_start_date, '2000-01-01') and coalesce(p.premium_end_date, current_date)
    qualify
        row_number()
            over (partition by
                -- Edge-case: Remove duplicates for UnitedHealthcare 2024 in October 2024
                -- Future long-term fix: Remove all edge-cases wherein contracts have duplicate providers per month.
                -- This requires investigating which edge-cases are legitimate vs. otherwise

                case
                    when m.selected_benefit_provider_id = 'daf1a83b-97da-40f0-bbec-76790a9cc67f' and k.month = '2024-10-01'
                        then {{ dbt_utils.generate_surrogate_key(['m.selected_benefit_provider_id', 'm.contract_id']) }}
                    when status_final = 'ENROLLED'
                        then {{ dbt_utils.generate_surrogate_key(['m.selected_benefit_provider_id', 'm.contract_id', 'benefit_type_final']) }}
                    else k.ba_contract_benefit_id
                end,
                k.month
            order by m.effective_to desc, revenue_share_amount desc nulls last)
        = 1

)

select

    -- Primary Key
    {{ dbt_utils.generate_surrogate_key(['month', 'ba_contract_benefit_id']) }} as unique_key,

    -- IDs
    ba_contract_benefit_id,
    ba_benefit_provider_id,
    contract_id,
    contract_oid,

    -- Strings
    contract_type,
    status_final as status,
    country,
    currency,
    benefit_type_final as benefit_type,
    benefit_provider_name,

    -- Numerics
    employee_period_contribution,
    client_total_contribution,
    total_period_contribution_final as total_period_contribution,
    total_period_contribution_usd,
    premium_percent,
    revenue_share_amount,
    revenue_share_amount_usd,

    -- Booleans
    is_offered,
    is_active,

    -- Dates
    month,

    -- Timestamps
    estimated_enrolled_at,
    contract_end_at

from final
