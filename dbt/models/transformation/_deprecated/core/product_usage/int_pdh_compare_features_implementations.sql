-- int_pdh_compare_features_implementations.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
    enabled = false,
  )
}}

with old as (
    select
        reporting_date,
        feature_name,
        count(*) as count_organizations,
        count_if(is_adopted) as count_organizations_adopted
    from {{ ref('int_organization_product_features_usage_daily') }}
    where reporting_date between current_date - interval '45 days' and current_date - interval '2 days'
    group by 1, 2
),

new as (
    select
        reporting_date,
        feature_name,
        count(*) as count_organizations,
        count_if(is_observed) as count_organizations_adopted
    from {{ ref('int_pdh_daily') }}
    where
        reporting_date between current_date - interval '45 days' and current_date - interval '2 days'
        and metric_category = 'adoption'
    group by 1, 2
),

joined as (
    select
        old.reporting_date,
        old.feature_name,
        old.count_organizations as cnt_old,
        old.count_organizations_adopted as cnt_adopted_old,
        coalesce(cnt_adopted_old / nullifzero(cnt_old), 0) * 100 as pct_adopted_old,
        coalesce(new.count_organizations, 0) as cnt_new,
        coalesce(new.count_organizations_adopted, 0) as cnt_adopted_new,
        coalesce(cnt_adopted_new / nullifzero(cnt_new), 0) * 100 as pct_adopted_new,
        coalesce(abs(cnt_old - cnt_new) / nullifzero(cnt_old), 0) * 100 as pct_cnt_orgs_diff,
        abs(pct_adopted_old - pct_adopted_new) as pp_adoption_diff

    from old
        left join new on old.reporting_date = new.reporting_date and old.feature_name = new.feature_name
),

features_comparison as (
    select
        feature_name,
        avg(pct_cnt_orgs_diff) as avg_pct_cnt_orgs_diff,
        avg(pp_adoption_diff) as avg_pp_adoption_diff,
        iff(
            avg_pct_cnt_orgs_diff < 0.5
            and avg_pp_adoption_diff < 0.5, true, false
        ) as is_migratable
    from joined
    group by 1
),

base as (
    select
        feature_name,
        category,
        data_team_ownership,
        is_migrated
    from {{ ref('int_product_features') }}
)

select
    base.feature_name,
    base.category,
    base.data_team_ownership,
    base.is_migrated,
    iff(not base.is_migrated, features_comparison.is_migratable, null) as is_migratable,
    iff(not base.is_migrated, round(features_comparison.avg_pct_cnt_orgs_diff, 2), null) as avg_pct_cnt_orgs_diff,
    iff(not base.is_migrated, round(features_comparison.avg_pp_adoption_diff, 2), null) as avg_pp_adoption_diff
from base
    left join features_comparison on base.feature_name = features_comparison.feature_name
