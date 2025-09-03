-- int_ba_benefit_enrollment_history_monthly

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['daily', 'eor']
) }}

-- General model logic:
-- Get daily history model and condense it into monthly. Prioritize ENROLLED records.
-- Then, join on Premiums to get monthly revenue estimates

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

-- Get most recent record per month, prioritizing ENROLLED records
benefits_history as (

    select
        date_trunc(month, date) as month,
        *
    from {{ ref('int_ba_benefit_enrollment_history_daily') }}
    qualify
        row_number()
            over (partition by
            -- Edge-case: Remove duplicates for UnitedHealthcare 2024 in October 2024.
            -- These records have null benefit_id's, so remove them from the surrogate key.
            -- Future long-term fix: Remove all edge-cases wherein contracts have duplicate providers per month.
            -- This requires investigating which edge-cases are legitimate vs. otherwise

                case
                    when employee_selected_provider_id = 'daf1a83b-97da-40f0-bbec-76790a9cc67f' and month = '2024-10-01'
                        then {{ dbt_utils.generate_surrogate_key(['employee_selected_provider_id', 'contract_id']) }}
                    else {{ dbt_utils.generate_surrogate_key(['employee_selected_provider_id', 'contract_id', 'benefit_id']) }}
                end,
                month
            order by status = 'ENROLLED' desc nulls last, date desc)
        = 1

),

-- Prepare data on individual providers and the benefits they provide
ba_benefit_providers as (

    select
        p.ba_benefit_provider_id,
        p.benefit_id,
        p.benefit_type,
        replace(upper(b.name), ' ', '_') as benefit_name,
        p.benefit_provider_name,
        p.is_administered_by_deel as is_ben_admin
    from {{ ref('stg_deel_benefits__benefit_providers') }} as p
        left join {{ ref('stg_deel_benefits__benefits') }} as b
            on p.benefit_id = b.benefit_id

),

-- List active contracts per month. Use this as a safeguard to make sure that enrolled benefits are not recorded for inactive contracts.
monthly_active_contracts as (

    select distinct
        date_trunc(month, date) as act_month,
        contract_id
    from {{ ref('int_contract_activity_daily') }}
    where is_active_on_date = true

),

-- Main join
final as (

    select distinct
        hist.month,
        hist.enrollment_to_employee_selection_id,
        hist.enrollment_id,
        hist.ba_contract_benefit_id,
        hist.employee_selected_provider_id,
        hist.contract_id,
        hist.contract_oid,
        convert_timezone('UTC', c_stg.timezone, c_stg.completed_at::timestamp_ntz) as contract_end_at_estimated,
        case
            when day(contract_end_at_estimated) != 1 then contract_end_at_estimated

            -- When the Contract End date is on the 1st of the month but the anticipated end date is the last day of the
            -- previous month, use the latter. This assures no monthly history is present for the current month.
            when datediff(day, c_stg.completion_date, contract_end_at_estimated) = 1 then c_stg.completion_date
            when
                datediff(day, c.end_date, contract_end_at_estimated) = 1
                then c.end_date
            else contract_end_at_estimated
        end as contract_end_at,
        hist.enrolled_at,
        hist.contract_type,
        hist.status,
        c_stg.country,
        c_stg.currency,
        iff(
            hist.contract_type = 'eor',
            b.benefit_name,
            b.benefit_type
        ) as benefit_type_final,
        coalesce(hist.employee_selected_provider_id, hist.client_selected_provider_id) as ba_benefit_provider_id,
        b.benefit_provider_name,
        b.is_ben_admin,
        hist.is_offered,
        act.contract_id is not null as is_active,
        hist.employee_period_contribution,
        hist.client_total_contribution,
        case -- Exception: For US clients on Feb 2024, total contribution = total_period_contribution + client_total_contribution
            when
                b.benefit_provider_name = 'UnitedHealthcare' and c_stg.country = 'US' and hist.month = '2024-02-01'
                then hist.employee_total_contribution + hist.client_total_contribution
            else hist.employee_total_contribution -- For all other cases, employee_total_contribution is a misnomer; actually is the total contribution
        end as total_period_contribution_final,
        total_period_contribution_final / fx.fx_rate as total_period_contribution_usd,
        p.premium_percent,
        iff(
            hist.status = 'ENROLLED'
            and not (datediff(
                month,
                coalesce(int_b.enrolled_at, '2000-01-01'),
                coalesce(int_b.ended_or_opted_out_at, '2100-01-01')
            ) = 1
            and hist.month != date_trunc(month, int_b.enrolled_at)),
            total_period_contribution_final * p.premium_percent,
            null
        ) as revenue_share_amount,
        revenue_share_amount / fx.fx_rate as revenue_share_amount_usd
    from benefits_history as hist
        left join ba_benefit_providers as b
            on coalesce(hist.employee_selected_provider_id, hist.client_selected_provider_id) = b.ba_benefit_provider_id
        left join {{ ref('stg_deel_public__contract') }} as c_stg
            on hist.contract_id = c_stg.contract_id
        left join {{ ref('int_contracts') }} as c
            on hist.contract_id = c.contract_id
        left join {{ ref('int_ba_benefits') }} as int_b
            on hist.enrollment_to_employee_selection_id = int_b.enrollment_to_employee_selection_id
        left join monthly_active_contracts as act
            on
                hist.contract_id = act.contract_id
                and hist.month = act.act_month
        left join {{ ref('benefits_premiums') }} as p
            on
                b.benefit_provider_name = p.benefit_provider_name
                and benefit_type_final = p.benefit_type
                and (p.country_code = 'GLOBAL' or c_stg.country = p.country_code)
                and hist.month between coalesce(p.premium_start_date, '2000-01-01') and coalesce(p.premium_end_date, current_date)
        left join fx_conversion as fx
            on c_stg.currency = fx.to_currency


)

select

    -- Primary Key
    {{ dbt_utils.generate_surrogate_key(['month', 'enrollment_to_employee_selection_id']) }} as unique_key,

    -- IDs
    enrollment_to_employee_selection_id,
    enrollment_id,
    ba_contract_benefit_id,
    ba_benefit_provider_id,
    employee_selected_provider_id,
    contract_id,
    contract_oid,

    -- Strings
    contract_type,
    status,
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
    is_ben_admin,

    -- Dates
    month,

    -- Timestamps
    enrolled_at,
    contract_end_at

from final
