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
        iac.contractor_profile_id as profile_id,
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
            on iac.contractor_profile_id = ip.profile_id
    where
        iac.contract_type_main = 'ic'
        and iac.contractor_profile_id is not null
        and iac.organization_id is not null
    group by all
),

profile_feature_union as ( -- Union all profile feature CTE's into one table
    select
        null as start_date,
        null as end_date,
        null as profile_id,
        null as feature_category,
        null as feature_name,
        null as metric_name,
        null as metric_result
),

final as ( -- Join daily_profile_spine to the profile features union cte
    select
        {{ dbt_utils.generate_surrogate_key(['spine.date', 'spine.profile_id', 'spine.organization_id']) }} as unique_key,
        spine.date,
        spine.profile_id,
        spine.organization_id

    from daily_profile_spine as spine
--         left join profile_feature_union as pfu
--             on
--                 spine.date between pfu.start_date and pfu.end_date
--                 and spine.profile_id = pfu.profile_id
)

select *
from final
