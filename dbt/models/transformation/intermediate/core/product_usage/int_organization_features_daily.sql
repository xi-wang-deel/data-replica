-- int_organization_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core', 'product_features']
  )
}}

with daily_organization_spine as ( -- import date / contract_id values for date spine
    select
        date::date as date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    group by all
),

deel_ai__count_deel_ai_conversations as (
    select
        created_at::date as start_date,
        created_at::date as end_date, -- measuring occurrence as instance in time
        organization_id,
        'ai' as feature_category,
        'deel_ai' as feature_name,
        'count_deel_ai_conversations' as metric_name,
        count(distinct conversation_id) as metric_result
    from {{ ref('stg_deel_wiki__conversations') }}
    where user_type = 'DEEL_USER'
    group by all
),

organization_feature_union as ( -- Union all organization feature CTE's into one table
    select *
    from deel_ai__count_deel_ai_conversations
),

final as ( -- Join daily_contract_spine to the contract features union cte
    select
        {{ dbt_utils.generate_surrogate_key(
            ['spine.date', 'spine.organization_id', 'ofu.feature_category', 'ofu.feature_name', 'ofu.metric_name']
        ) }} as unique_key,

        spine.date,
        spine.organization_id,

        ofu.feature_category,
        ofu.feature_name,
        ofu.metric_name,
        ofu.metric_result

    from daily_organization_spine as spine
        left join organization_feature_union as ofu
            on
                spine.date between ofu.start_date and ofu.end_date
                and spine.organization_id = ofu.organization_id
)

select *
from final
