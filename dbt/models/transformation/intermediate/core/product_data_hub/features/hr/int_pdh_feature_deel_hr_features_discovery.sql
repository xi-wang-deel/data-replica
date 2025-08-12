-- int_pdh_feature_deel_hr_features_discovery.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy = 'delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date']
) }}

with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

feature_discovery as (
    select
        enabled_orgs.deel_hr_onboarding_completed_date,
        coalesce(steps.completed_at, enabled_orgs.deel_hr_onboarding_completed_date) as completion_date,
        entity.external_id as organization_id,
        count(case when steps.status = 'DONE' then steps.step_id end) as completed_steps
    from {{ ref('stg_deel_onboarding__products') }} as products
        left join {{ ref('stg_deel_onboarding__active_products') }} as active_products
            on
                products.product_id = active_products.product_id
        inner join
            ( -- orgs start to see activation list from when they complete the deel hr onboarding
                select
                    c.entity_id,
                    c.completed_at::date as deel_hr_onboarding_completed_date
                from {{ ref('stg_deel_onboarding__products') }} as p
                    inner join {{ ref('stg_deel_onboarding__active_products') }} as ap
                        on
                            p.product_id = ap.product_id
                    inner join {{ ref('stg_deel_onboarding__checklists') }} as c
                        on
                            ap.active_product_id = c.active_product_id
                where
                    p.product_slug = 'setup_basic'
                    and c.completed_at is not null
            ) as enabled_orgs
            on
                active_products.entity_id = enabled_orgs.entity_id
        left join {{ ref('stg_deel_onboarding__checklists') }} as checklists
            on
                active_products.active_product_id = checklists.active_product_id
        left join {{ ref('stg_deel_onboarding__entities') }} as entity
            on
                checklists.entity_id = entity.entity_id
        left join {{ ref('stg_deel_onboarding__steps') }} as steps
            on
                checklists.checklist_id = steps.checklist_id
    where
        products.product_slug = 'hris_activation_list'
    group by all
),

completed_steps_30d as (
    select
        spine.reporting_date,
        spine.organization_id,
        sum(thirtyd.completed_steps) as completed_steps_30d
    from spine
        left join feature_discovery as thirtyd
            on
                spine.organization_id = thirtyd.organization_id
                and greatest(thirtyd.completion_date, thirtyd.deel_hr_onboarding_completed_date) between spine.reporting_date - 30 and spine.reporting_date
    where spine.total_contracts_active > 0
    group by all
),

joined as (--for each org we only select days after the onboarding is completed + in which the org had at least 1 contract
    select
        spine.reporting_date,
        spine.organization_id,
        sum(feature_discovery.completed_steps) as completed_steps -- all time
    from spine
        inner join feature_discovery
            on
                spine.organization_id = feature_discovery.organization_id
                and spine.reporting_date >= greatest(feature_discovery.completion_date, feature_discovery.deel_hr_onboarding_completed_date)
    where spine.total_contracts_active > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'count_discovery_steps_completed' as metric_name,
        coalesce(joined.completed_steps, 0) as metric_value,
        case
            when metric_value >= 4 then 'adopted'
            when metric_value > 0 then 'early_adoption'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_features_discovery'
),

activation_metric as (
    select
        completed_steps_30d.reporting_date,
        completed_steps_30d.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'activation' as metric_category,
        'count_discovery_steps_completed_30d' as metric_name,
        coalesce(completed_steps_30d.completed_steps_30d, 0) as metric_value,
        case
            when metric_value >= 1 then 'activated'
            else 'no_activation'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'activated', false) as is_observed
    from completed_steps_30d
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_features_discovery'
),

unioned as (
    select * from adoption_metric
    union all
    select * from activation_metric
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name',
         'metric_category']) }} as unique_key,
        *
    from unioned
)

select *
from final
