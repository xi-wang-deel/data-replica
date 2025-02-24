-- fincrime_transaction_monitoring_withdrawals.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['hourly']
) }}

{%- set risky_withdrawal_methods = "('pay_pal', 'binance', 'coinbase')" -%}

{%- set middle_east_countries = "('AF', 'BH', 'CY', 'EG', 'IR', 'IQ', 'IL', 'JO', 'KW', 'LB', 'OM', 'PS', 'QA', 'SA', 'SY', 'TR', 'AE', 'YE')" -%}


-- (7) Retrieve median withdrawal amount per withdrawer (profile_id) for weekly / month / quarterly
-- Do for more than X amount of active contracts?
with timelined_medians as (
    select
        withdrawer_profile_id,
        date_trunc('week', created_at) as week_of_year,
        date_trunc('month', created_at) as month_of_year,
        date_trunc('quarter', created_at) as quarter_of_year,
        percentile_cont(0.5) within group (order by withdrawal_amount_usd)
            over (partition by withdrawer_profile_id, date_trunc('week', created_at))
            as weekly_median,
        percentile_cont(0.5) within group (order by withdrawal_amount_usd)
            over (partition by withdrawer_profile_id, date_trunc('month', created_at))
            as monthly_median,
        percentile_cont(0.5) within group (order by withdrawal_amount_usd)
            over (partition by withdrawer_profile_id, date_trunc('quarter', created_at))
            as quarterly_median,
        percentile_cont(0.5) within group (order by withdrawal_amount_usd) over (partition by withdrawer_profile_id) as lifetime_median
    from
        {{ ref('fact_withdrawals') }}
    where
        created_at < dateadd(day, -30, current_timestamp())
        and created_at >= dateadd(year, -1, current_timestamp())
),

-- first cte: removes duplicates caused by withfrawals being in the same week/month etc.
-- second cte: group by profile id and calculate median of medians
weekly_values as (
    select distinct
        withdrawer_profile_id,
        week_of_year,
        weekly_median
    from
        timelined_medians
),

weekly_medians as (
    select
        withdrawer_profile_id,
        median(weekly_median) as weekly_median
    from
        weekly_values
    group by
        withdrawer_profile_id
),

monthly_values as (
    select distinct
        withdrawer_profile_id,
        week_of_year,
        monthly_median
    from
        timelined_medians
),

monthly_medians as (
    select
        withdrawer_profile_id,
        median(monthly_median) as monthly_median
    from
        monthly_values
    group by
        withdrawer_profile_id
),

quarterly_values as (
    select distinct
        withdrawer_profile_id,
        week_of_year,
        quarterly_median
    from
        timelined_medians
),

quarterly_medians as (
    select
        withdrawer_profile_id,
        median(quarterly_median) as quarterly_median
    from
        quarterly_values
    group by
        withdrawer_profile_id
),

lifetime_medians as (
    select distinct
        withdrawer_profile_id,
        lifetime_median
    from
        timelined_medians
),

-- (5) Total $ amount withdrawn within 1 month exceeds 25k USD AND there were more than 3 withdrawals initiated within that time period
grouped_withdrawals as (
    select
        withdrawer_profile_id,
        count(*) as total_pair_count_last_30_days,
        sum(withdrawal_amount_usd) as total_pair_withdrawal_amount_usd_last_30_days
    from
        {{ ref('fact_withdrawals') }}
    where
        created_at >= dateadd(day, -30, current_timestamp())
    group by
        withdrawer_profile_id
),

-- (1, 3, 9) Retrieve basic information from withdrawals table
withdrawals as (
    select
        withdraw.withdrawal_id,
        withdraw.withdrawer_profile_id,
        withdraw.payment_method,
        withdraw.country,
        withdraw.withdrawal_amount_usd,
        withdraw.created_at,
        withdraw.account_number,
        withdraw.beneficiary_name,
        withdraw.withdrawal_method,
        withdraw.payments_method_uuid,
        withdraw.purpose,
        riskscore.normalized_risk_score as contractor_risk_score,
        grwi.total_pair_count_last_30_days,
        grwi.total_pair_withdrawal_amount_usd_last_30_days,
        case when wm.weekly_median = 0 then null else round((withdraw.withdrawal_amount_usd - wm.weekly_median) / wm.weekly_median, 2) end
            as increase_rate_from_weekly_median,
        case when mm.monthly_median = 0 then null else round((withdraw.withdrawal_amount_usd - mm.monthly_median) / mm.monthly_median, 2) end
            as increase_rate_from_monthly_median,
        case when qm.quarterly_median = 0 then null else round((withdraw.withdrawal_amount_usd - qm.quarterly_median) / qm.quarterly_median, 2) end
            as increase_rate_from_quarterly_median,
        case when lm.lifetime_median = 0 then null else round((withdraw.withdrawal_amount_usd - lm.lifetime_median) / lm.lifetime_median, 2) end
            as increase_rate_from_lifetime_median
    from
        {{ ref('fact_withdrawals') }} as withdraw
        left join
            {{ ref('fincrime_risk_scoring_contractor') }} as riskscore
            on withdraw.withdrawer_profile_id = riskscore.profile_id
        left join
            weekly_medians as wm
            on withdraw.withdrawer_profile_id = wm.withdrawer_profile_id
        left join
            monthly_medians as mm
            on withdraw.withdrawer_profile_id = mm.withdrawer_profile_id
        left join
            quarterly_medians as qm
            on withdraw.withdrawer_profile_id = qm.withdrawer_profile_id
        left join
            lifetime_medians as lm
            on withdraw.withdrawer_profile_id = lm.withdrawer_profile_id
        left join
            grouped_withdrawals as grwi
            on withdraw.withdrawer_profile_id = grwi.withdrawer_profile_id
    where
        withdraw.created_at >= dateadd(day, -30, current_timestamp())
),

-- Client Refunds
client_refunds_name_match as (
    select
        withd.withdrawal_id,
        met.data:name as withdrawal_method_name,
        array_agg(le.name) as expected_names,
        max(soundex(le.name) = soundex(met.data:name)) as soundex_match,
        max(jarowinkler_similarity(met.data:name, le.name)) > 70 as levenshtein_match
    from withdrawals as withd
        inner join {{ ref('stg_deel_payments__method') }} as met
            on withd.payments_method_uuid = met.payment_method_uuid
        inner join {{ ref('stg_deel_public__client_methods') }} as cm
            on met.payment_method_uuid = cm.payments_method_uuid
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on cm.organization_id = le.organization_id
        inner join {{ ref('stg_deel_public__organizations') }} as org
            on cm.organization_id = org.organization_id
    group by
        org.name,
        withd.withdrawal_id,
        met.data:name
),

-- (2) Retrieve records where risky payment methods were used for the first time within the last month.
first_time_used_risky_method as (
    select
        withdrawer_profile_id,
        true as used_risky_method_first_time
    from
        {{ ref('fact_withdrawals') }}
    where
        payment_method in {{ risky_withdrawal_methods }}
    group by
        withdrawer_profile_id
    having
        max(case when payment_method not in {{ risky_withdrawal_methods }} and created_at >= dateadd(month, -1, current_date()) then 1 else 0 end) = 0
        and max(case when payment_method in {{ risky_withdrawal_methods }} and created_at >= dateadd(month, -1, current_date()) then 1 else 0 end) = 1
),

-- (4) Multiple Contractors Sending Withdrawals to Same Beneficiary (ACCOUNT)
-- For beneficiary name will have to use payload in RAW.DEEL_PUBLIC.WITHDRAW_METHOD
distinct_profile_counts_account_number as (
    select
        withd1.withdrawer_profile_id,
        withd1.account_number,
        count(distinct withd2.withdrawer_profile_id) as distinct_profile_count
    from
        withdrawals as withd1
        inner join
            withdrawals as withd2
            on
                withd1.account_number = withd2.account_number
                and withd1.withdrawer_profile_id != withd2.withdrawer_profile_id
    group by
        withd1.withdrawer_profile_id, withd1.account_number
),

max_distinct_profiles_sharing_account_number as (
    select
        withdrawer_profile_id,
        max(distinct_profile_count) as max_distinct_profiles_sharing_account_number
    from
        distinct_profile_counts_account_number
    group by
        withdrawer_profile_id
),

distinct_profile_counts_beneficiary_name as (
    select
        withd1.withdrawer_profile_id,
        withd1.beneficiary_name,
        count(distinct withd2.withdrawer_profile_id) as distinct_profile_count
    from
        withdrawals as withd1
        inner join
            withdrawals as withd2
            on
                withd1.beneficiary_name = withd2.beneficiary_name
                and withd1.withdrawer_profile_id != withd2.withdrawer_profile_id
    group by
        withd1.withdrawer_profile_id, withd1.beneficiary_name
),

max_distinct_profiles_sharing_beneficiary_name as (
    select
        withdrawer_profile_id,
        max(distinct_profile_count) as max_distinct_profiles_sharing_beneficiary_name
    from
        distinct_profile_counts_beneficiary_name
    group by
        withdrawer_profile_id
),

withdrawal_method_ratio_last_6_months as (
    select
        withdrawer_profile_id,
        payment_method,
        count(*) as same_method_count,
        count(*) / sum(count(*)) over (partition by withdrawer_profile_id) as withdrawal_method_used_ratio_last_6_months
    from
        {{ ref('fact_withdrawals') }}
    where
        created_at >= dateadd(month, -6, current_date())
    group by
        withdrawer_profile_id,
        payment_method
),

admin_tags as (
    select
        profile_id,
        max(coalesce(lower(tag_name) = 'tm-safe', false)) as is_safe,
        max(coalesce(lower(tag_name) = 'tm-monitor', false)) as is_monitor,
        max(coalesce(lower(tag_name) = 'deeler', false)) as is_deeler
    from
        {{ ref('product_admin_tags') }}
    where profile_id is not null
    group by profile_id
)

select
    withd.withdrawal_id,
    withd.withdrawer_profile_id,
    withd.payment_method,
    withd.withdrawal_amount_usd,
    withd.country,
    withd.country in {{ middle_east_countries }} as country_in_middle_east,
    withd.account_number,
    withd.beneficiary_name,
    withd.purpose,
    wmr.withdrawal_method_used_ratio_last_6_months,
    coalesce(adt.is_safe, false) as is_safe,
    coalesce(adt.is_monitor, false) as is_monitor,
    prof.name as profile_name,
    prof.legal_company_name,
    prof.email,
    prof.created_at as profile_created_at,
    datediff(month, prof.created_at, current_date()) as profile_lifetime_months,
    coalesce(withd.beneficiary_name = profile_name or withd.beneficiary_name = prof.legal_company_name, false) as name_matches,
    withd.contractor_risk_score,
    withd.total_pair_count_last_30_days,
    withd.total_pair_withdrawal_amount_usd_last_30_days,
    withd.increase_rate_from_weekly_median,
    withd.increase_rate_from_monthly_median,
    withd.increase_rate_from_quarterly_median,
    withd.increase_rate_from_lifetime_median,
    coalesce(ftur.used_risky_method_first_time, false) as used_risky_method_first_time,
    coalesce(mdpsa.max_distinct_profiles_sharing_account_number, 0) as number_of_profiles_sharing_account_number,
    coalesce(mdpsb.max_distinct_profiles_sharing_beneficiary_name, 0) as number_of_profiles_sharing_beneficiary_name,
    (clre.soundex_match or clre.levenshtein_match) as client_name_match_legal_entity,
    withd.created_at,
    current_timestamp() as saved_at
from
    withdrawals as withd
    left join first_time_used_risky_method as ftur
        on withd.withdrawer_profile_id = ftur.withdrawer_profile_id
    left join max_distinct_profiles_sharing_account_number as mdpsa
        on withd.withdrawer_profile_id = mdpsa.withdrawer_profile_id
    left join max_distinct_profiles_sharing_beneficiary_name as mdpsb
        on withd.withdrawer_profile_id = mdpsb.withdrawer_profile_id
    left join {{ ref('dim_profile') }} as prof
        on withd.withdrawer_profile_id = prof.profile_id
    left join withdrawal_method_ratio_last_6_months as wmr
        on
            withd.withdrawer_profile_id = wmr.withdrawer_profile_id
            and withd.payment_method = wmr.payment_method
    left join admin_tags as adt
        on withd.withdrawer_profile_id = adt.profile_id
    left join client_refunds_name_match as clre
        on withd.withdrawal_id = clre.withdrawal_id
where
    prof.domain not in ('deel', 'letsdeel')
    and coalesce(adt.is_deeler, false) = false
    and (
        (withd.purpose = 'client_refund' and (clre.soundex_match or clre.levenshtein_match) = false)
        or (withd.purpose != 'client_refund')
    )
