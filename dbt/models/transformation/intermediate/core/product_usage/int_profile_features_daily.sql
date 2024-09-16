-- int_profile_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_usage']
  )
}}

-- ideal schema > unique_key | date | organization_id | profile_id | feature_category | feature_name | metric_name | metric_result
-- all metric_results represented as integers

with daily_profile_spine as ( -- import date / profile_id values for date spine
    select
        iac.date::date as date,
        iac.worker_profile_id as profile_id,
        iac.organization_id,

        -- Example Flags that might be helpful
        ip.is_deel_card_user,
        ip.got_deel_card_at,
        ip.has_active_deel_card,
        ip.is_active_deel_card_user,
        ip.is_eligible_for_advance,
        ip.is_contractor_blocked,
        ip.profile_blocked_at
    from {{ ref('int_all_contracts_activity') }} as iac
        left join {{ ref('int_profile') }} as ip
            on iac.worker_profile_id = ip.profile_id
    where
        iac.contract_type_main = 'ic'
        and iac.worker_profile_id is not null
        and iac.organization_id is not null
    group by all
),

cte1_fintech_count_ic_profiles_w_approved_advance as (
    select
        a.contractor_id as profile_id,
        c.organization_id,
        a.approved_at as advance_date,
        1 as advance_index
    from {{ ref('int_deel_advances') }} as a
        inner join {{ ref('int_contracts') }} as c
            on a.contract_id = c.contract_id
    where a.approved_at is not null
    union all
    select
        a.contractor_id as profile_id,
        c.organization_id,
        coalesce(a.settled_at, a.due_date) as advance_date,
        -1 as advance_index
    from {{ ref('int_deel_advances') }} as a
        inner join {{ ref('int_contracts') }} as c
            on a.contract_id = c.contract_id
    where a.approved_at is not null
),

cte2_fintech_count_ic_profiles_w_approved_advance as (
    select
        *,
        sum(advance_index) over (
            partition by profile_id, organization_id
            order by advance_date rows between unbounded preceding and current row
        ) as index_sum
    from cte1_fintech_count_ic_profiles_w_approved_advance
),

cte3_fintech_count_ic_profiles_w_approved_advance as (
    select
        advance_date,
        profile_id,
        organization_id,
        floor((row_number() over (
            partition by profile_id, organization_id
            order by advance_date
        ) - 1) / 2) as advance_range
    from cte2_fintech_count_ic_profiles_w_approved_advance
    where
        (advance_index = 1 and index_sum = 1)
        or (advance_index = -1 and index_sum = 0)
),

cte4_fintech_count_ic_profiles_w_approved_advance as (
    select
        profile_id,
        organization_id,
        advance_range,
        min(advance_date) as start_date,
        max(advance_date) as end_date
    from cte3_fintech_count_ic_profiles_w_approved_advance
    group by 1, 2, 3
),

fintech_count_ic_profiles_w_approved_advance as (
    select
        start_date,
        end_date, -- measuring occurrence as instance in time
        profile_id,
        organization_id,
        'fintech' as feature_category,
        'deel_advance' as feature_name,
        'count_ic_profiles_w_ongoing_approved_advance' as metric_name,
        1 as metric_result
    from cte4_fintech_count_ic_profiles_w_approved_advance
),

profile_feature_union as ( -- Union all profile feature CTE's into one table
    select *
    from fintech_count_ic_profiles_w_approved_advance
),

final as ( -- Join daily_profile_spine to the profile features union cte
    select
        {{ dbt_utils.generate_surrogate_key(['spine.date', 'spine.profile_id', 'spine.organization_id']) }} as unique_key,
        spine.date,
        spine.profile_id,
        spine.organization_id,
        pfu.feature_category,
        pfu.feature_name,
        pfu.metric_name,
        pfu.metric_result
    from daily_profile_spine as spine
        left join profile_feature_union as pfu
            on
                spine.date between pfu.start_date and pfu.end_date
                and spine.profile_id = pfu.profile_id
                and spine.organization_id = pfu.organization_id
)

select *
from final
