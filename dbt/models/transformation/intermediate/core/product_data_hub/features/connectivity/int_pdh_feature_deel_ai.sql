-- int_pdh_feature_deel_ai

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}


with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

daily_ai_conversations as (
    select
        conversation_initiated_at::date as reporting_date,
        organization_id
    from {{ ref('int_deel_ai_conversation_messages') }}
    where
        user_category in ('client', 'worker', 'deel_everywhere')
        and message_type = 'ai'
        and organization_id is not null
        and organization_id != '0'
    group by 1, 2
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        boolor_agg(aic.organization_id is not null) as has_deel_ai_conversation_last_30_days
    from spine
        left join daily_ai_conversations as aic on
            spine.organization_id = aic.organization_id
            and aic.reporting_date between spine.reporting_date - interval '29 days' and spine.reporting_date
    where spine.total_contracts_active > 0
    group by 1, 2
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_orgs_has_deel_ai_conversation_last_30_days' as metric_name,
        iff(joined.has_deel_ai_conversation_last_30_days, 1, 0) as metric_value,
        case
            when metric_value = 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_ai'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final
