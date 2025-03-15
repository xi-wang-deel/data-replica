-- int_pdh_feature_roles.sql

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

unioned_roles as (
    select
        profile_id,
        organization_id,
        'team_role' as role_type,
        role
    from {{ ref('int_team_profiles') }}
    where role is not null
    group by all

    union all

    select
        profile_id,
        organization_id,
        'org_role' as role_type,
        role
    from {{ ref('int_organization_profiles') }}
    where role is not null
    group by all
),

roles_filtered as (
    select
        profile_id,
        organization_id
    from unioned_roles
    group by 1, 2
    having
        listagg(iff(role_type = 'org_role', role, null), ',') not ilike '%ORGANIZATION_ADMIN%'
        and listagg(iff(role_type = 'team_role', role, null), ',') not ilike '%ADMIN%'
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        spine.profiles_with_contract_active,
        rf.profile_id
    from spine
        left join roles_filtered as rf
            on spine.organization_id = rf.organization_id
    where spine.total_contracts_active > 0
    group by 1, 2, 3, 4
),

agg as (
    select
        joined.reporting_date,
        joined.organization_id,
        joined.profiles_with_contract_active,
        count(distinct joined.profile_id) as cnt_profiles
    from joined
    group by 1, 2, 3
),

adoption_metric as (
    select
        spine.reporting_date,
        spine.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_profiles_w_non_admin_roles_assigned' as metric_name,
        round(spine.cnt_profiles / nullif(spine.profiles_with_contract_active, 0), 2) as metric_value,
        case
            when spine.cnt_profiles != 0 and spine.cnt_profiles < 2 then 'early_adoption'
            when spine.cnt_profiles >= 2 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from agg as spine
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'roles'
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
