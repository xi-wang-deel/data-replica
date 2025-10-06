-- int_contractor_balances_daily

{{
  config(
    materialized = 'incremental',
    schema = 'fintech',
    unique_key = 'contractor_balances_daily_id',
    incremental_strategy = 'delete+insert',
    on_schema_change = 'sync_all_columns',
    transient = false,
    tags = ['hourly', 'daily_full_refresh']
  )
}}


with base_balances as ( -- table of transactions & profile balances from 2019-01-01
    select
        profile_id,
        transaction_currency,
        contract_contractor_type,
        cumulative_sum_amount_usd,
        cumulative_sum_amount_local_currency,
        deel_cumulative_sum_amount_local_currency,
        deel_cumulative_sum_amount_usd,
        paid_at,
        date_trunc('day', paid_at) as paid_date,
        is_eod_balance,
        has_currently_active_contract,
        _fivetran_synced

    from {{ ref('int_contractor_balances') }}
    where paid_at >= '2019-01-01'
),

profile__has_currently_active_contract as (
    select
        profile_id,
        max(has_currently_active_contract) as has_currently_active_contract
    from base_balances
    group by all
),

-- we want to incrementalize based on the last synced for each profile / currency
-- so we only get balances for those
updated_profiles as ( -- contractor profile balance date range. it will be used to filter the dates the contractor had a balance <> 0
    select
        profile_id,
        transaction_currency,
        min(paid_at) as min_date,
        max(paid_at) as max_date,
        max(_fivetran_synced) as last_synced

    from base_balances
    group by all
    {% if is_incremental() %}
        having last_synced >= (select dateadd('day', -1, max(last_synced)) from {{ this }})
    {% endif %}
),

-- we will only get all data for the affected profile / currency keys, and recompute all of the balances for each pair
-- the insert_overwrite strategy will take care of deleting the balances for the affected pairs,
-- and then will add all of the recomputed data
base_balances_filtered as (
    select bb.*
    from base_balances as bb
        inner join updated_profiles as up
            on
                bb.profile_id = up.profile_id
                and bb.transaction_currency = up.transaction_currency
),

base_profiles as ( -- filter only eod balances for each contractor
    select
        base_profiles.profile_id,
        base_profiles.transaction_currency,
        base_balances.contract_contractor_type,
        base_profiles.min_date as min_date,
        iff(base_balances.cumulative_sum_amount_usd = 0, base_profiles.max_date, current_date()) as max_date,
        base_profiles.last_synced
    from updated_profiles as base_profiles
        left join base_balances_filtered as base_balances
            on
                base_profiles.profile_id = base_balances.profile_id
                and base_profiles.transaction_currency = base_balances.transaction_currency
                and base_profiles.max_date = base_balances.paid_at
                and base_balances.is_eod_balance = true
),

base_dates_profiles as ( -- join all dates from dim_dates with contractor balances
    select
        dim_date.date,
        base_profiles.profile_id,
        base_profiles.transaction_currency,
        base_profiles.contract_contractor_type,
        base_profiles.min_date,
        base_profiles.last_synced

    from {{ ref('int_date') }} as dim_date
        left join base_profiles
            on
                dim_date.date >= base_profiles.min_date::date
                and dim_date.date <= base_profiles.max_date::date
    where dim_date.date >= '2019-01-01' and dim_date.date < current_date()
),

balances_eod_fix as ( -- filling contractor balances with previous balance for days the contractor had 0 transactions
    select
        dd.date,
        last_day(dd.date) = dd.date as is_last_day_month,
        dd.profile_id,
        dd.transaction_currency,
        dd.contract_contractor_type,
        base.cumulative_sum_amount_usd,
        dd.min_date,
        dd.last_synced,

        /*Balance EOD */
        lag(base.cumulative_sum_amount_usd) ignore nulls
            over (partition by dd.profile_id, dd.transaction_currency order by dd.date asc)
            as lag_balance_eod_usd,
        coalesce(base.cumulative_sum_amount_usd, lag_balance_eod_usd) as balance_eod_usd,
        base.cumulative_sum_amount_local_currency,
        lag(base.cumulative_sum_amount_local_currency) ignore nulls
            over (partition by dd.profile_id, dd.transaction_currency order by dd.date asc)
            as lag_balance_eod_lc,
        coalesce(base.cumulative_sum_amount_local_currency, lag_balance_eod_lc) as balance_eod_lc,

        /*Deel Balance EOD (exclude subledger transactions) */
        lag(base.deel_cumulative_sum_amount_usd) ignore nulls
            over (partition by dd.profile_id, dd.transaction_currency order by dd.date asc)
            as lag_deel_balance_eod_usd,
        coalesce(base.deel_cumulative_sum_amount_usd, lag_deel_balance_eod_usd) as deel_balance_eod_usd,
        base.deel_cumulative_sum_amount_local_currency,
        lag(base.deel_cumulative_sum_amount_local_currency) ignore nulls
            over (partition by dd.profile_id, dd.transaction_currency order by dd.date asc)
            as lag_deel_balance_eod_lc,
        coalesce(base.deel_cumulative_sum_amount_local_currency, lag_deel_balance_eod_lc) as deel_balance_eod_lc

    from base_dates_profiles as dd
        left join base_balances_filtered as base
            on
                dd.date = base.paid_date
                and dd.profile_id = base.profile_id
                and dd.transaction_currency = base.transaction_currency
                and base.is_eod_balance = true
    qualify balance_eod_usd is not null
),

balances_eod_count_positive_days as ( --calculate the count of days contractor had a positive or negative balance
    select
        profile_id,
        transaction_currency,
        contract_contractor_type,
        balance_eod_usd,
        balance_eod_lc,
        deel_balance_eod_lc,
        deel_balance_eod_usd,
        date as balance_date,
        min_date,
        last_synced,

        lead(balance_eod_lc) over (partition by profile_id, transaction_currency order by balance_date asc) as lead_balance_lc,
        lag(balance_eod_lc) over (partition by profile_id, transaction_currency order by balance_date asc) as lag_balance_lc,
        /*
        lag_balance <= 0 will capture if this is the first date the contractor had a positive balance
        */
        min_date::date = balance_date as is_initial_balance_date,
        iff((lag_balance_lc <= 0 or is_initial_balance_date) and balance_eod_lc > 0, balance_date, null) as positive_after_zero_date_lc,
        iff((lag_balance_lc >= 0 or is_initial_balance_date) and balance_eod_lc < 0, balance_date, null) as negative_after_zero_date_lc

    from balances_eod_fix
),

base_withdrawals as (
    select distinct
        withdrawer_profile_id as profile_id,
        transaction_currency as last_initial_withdrawal_currency
    from {{ ref('fact_withdrawals') }} --to be referenced to transformation
    qualify row_number() over (partition by withdrawer_profile_id order by created_at desc) = 1
),

base_final as (
    select
        bc.balance_date,
        bc.profile_id,
        bc.balance_eod_usd,
        bc.balance_eod_lc,
        bc.deel_balance_eod_lc,
        bc.deel_balance_eod_usd,
        bc.transaction_currency,
        bc.contract_contractor_type,
        bc.last_synced,
        bw.last_initial_withdrawal_currency,
        {{ generate_admin_link('user', 'bc.profile_id') }} as admin_link_to_profile,
        last_day(bc.balance_date) = bc.balance_date as is_last_day_month,
        do.name = 'Deel HQ' as is_deel_internal,
        pac.has_currently_active_contract,

        /*
        this will get the last date the contractor had a positive/negative balance
        */
        lag(bc.positive_after_zero_date_lc) ignore nulls
            over (partition by bc.profile_id, bc.transaction_currency order by bc.balance_date asc)
            as positive_after_zero_date_row_lc,
        lag(bc.negative_after_zero_date_lc) ignore nulls
            over (partition by bc.profile_id, bc.transaction_currency order by bc.balance_date asc)
            as negative_after_zero_date_row_lc,

        /*
        If the balance is still different than zero, it will get the date it started.
        for the first day the balance is different than zero the after_zero_date_row will show the last diff than zero date balance. For the first date, that's why this transformation is necessary, to get the first date the balance is different than zero
        */
        iff(bc.balance_eod_lc > 0, coalesce(bc.positive_after_zero_date_lc, positive_after_zero_date_row_lc), null) as positive_zero_date_lc,
        iff(bc.balance_eod_lc < 0, coalesce(bc.negative_after_zero_date_lc, negative_after_zero_date_row_lc), null) as negative_zero_date_lc,

        datediff(day, positive_zero_date_lc, bc.balance_date) + 1 as count_positives_balance_days,
        datediff(day, negative_zero_date_lc, bc.balance_date) + 1 as count_negative_balance_days,
        case
            when count_negative_balance_days >= 30 then 'negative 30+ days'
            when count_negative_balance_days > 0 then 'negative 0-29 days'
            when count_positives_balance_days >= 30 or count_negative_balance_days then 'positive 30+ days'
            when count_positives_balance_days > 0 or count_negative_balance_days then 'positive 0-29 days'
            when count_negative_balance_days is null or count_negative_balance_days is null then 'zero'
        end as count_balance_days_type

    from balances_eod_count_positive_days as bc
        left join {{ ref('int_profile') }} as dp
            on bc.profile_id = dp.profile_id
        left join {{ ref('base_organization') }} as do
            on dp.last_organization_id = do.organization_id
        left join base_withdrawals as bw
            on bc.profile_id = bw.profile_id
        left join profile__has_currently_active_contract as pac
            on bc.profile_id = pac.profile_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['profile_id' , 'balance_date', 'transaction_currency']) }} as contractor_balances_daily_id,

        -- Strings
        profile_id,
        admin_link_to_profile,
        count_balance_days_type,
        transaction_currency as currency,
        contract_contractor_type,

        -- Numerics
        balance_eod_usd,
        balance_eod_lc,
        deel_balance_eod_usd,
        deel_balance_eod_lc,
        count_positives_balance_days,
        count_negative_balance_days,

        -- Booleans
        is_last_day_month,
        is_deel_internal,
        has_currently_active_contract,

        -- Dates
        balance_date,

        -- Timestamps
        last_synced,
        sysdate() as loaded_at

    from base_final
)

select * from final
