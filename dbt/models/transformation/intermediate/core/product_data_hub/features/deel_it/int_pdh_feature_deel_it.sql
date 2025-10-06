-- int_pdh_feature_deel_it.sql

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

enablement_data as (
    /* Organizations that are enabled for Deel IT */
    select
        organization_id,
        deel_it_activated_at::date as deel_it_activated_date
    from {{ ref('base_organization') }}
    where
        is_deel_it_enabled = true
        and deel_it_activated_at is not null
),

adoption_data as (
    /* Adoption data from the organization adoption model */
    select
        deel_organization_id as organization_id,
        organization_tier,
        has_ever_ordered_free_tier,
        adoption_date,
        coalesce(valid_to_date, current_date()) as valid_to_date
    from {{ ref('int_deel_it_organization_adoption') }}
),

enablement_joined as (
    /* Join spine with enablement data - includes all orgs, marks enabled ones */
    select
        spine.reporting_date,
        spine.organization_id,
        enablement_data.organization_id as enabled_org_id
    from spine
        left join enablement_data
            on spine.organization_id = enablement_data.organization_id
            and spine.reporting_date >= enablement_data.deel_it_activated_date
),

adoption_joined as (
    /* Join spine with adoption data - only includes enabled orgs with adoption status */
    select
        spine.reporting_date,
        spine.organization_id,
        max(adoption_data.organization_tier) as organization_tier,
        max(adoption_data.has_ever_ordered_free_tier) as has_ever_ordered_free_tier
        /* Using max() to ensure grain is always reporting_date and org_id */
    from spine
        left join adoption_data
            on spine.organization_id = adoption_data.organization_id
            and spine.reporting_date between adoption_data.adoption_date 
            and adoption_data.valid_to_date
    group by all
),

enablement_metric as (
    /* Track which organizations have Deel IT enabled */
    select
        enablement_joined.reporting_date,
        enablement_joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'enablement' as metric_category,
        'deel_it_enabled' as metric_name,
        case
            when enablement_joined.enabled_org_id is not null then 1
            else 0
        end as metric_value,
        case
            when enablement_joined.enabled_org_id is not null then 'enabled'
            else 'no_enablement'
        end as feature_metric_status,
        case
            when enablement_joined.enabled_org_id is not null then true
            else false
        end as is_observed
    from enablement_joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_it'
),

adoption_metric as (
    /* Track adoption status for enabled organizations */
    select
        adoption_joined.reporting_date,
        adoption_joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'deel_it_adopted' as metric_name,
        case
            when adoption_joined.organization_tier = 'Paid' then 3
            when adoption_joined.organization_tier = 'Free' and adoption_joined.has_ever_ordered_free_tier = true then 2
            when adoption_joined.organization_tier = 'Free' and adoption_joined.has_ever_ordered_free_tier != true then 1
            else 0
        end as metric_value,
        case
            when adoption_joined.organization_tier = 'Paid' then 'adoption_paid'
            when adoption_joined.organization_tier = 'Free' and adoption_joined.has_ever_ordered_free_tier = true then 'adoption_free'
            when adoption_joined.organization_tier = 'Free' and adoption_joined.has_ever_ordered_free_tier != true then 'no_adoption'
            else 'no_adoption'
        end as feature_metric_status,
        case
            when adoption_joined.organization_tier = 'Paid' 
                or (adoption_joined.organization_tier = 'Free' and adoption_joined.has_ever_ordered_free_tier = true) 
                then true
            else false
        end as is_observed
    from adoption_joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_it'
),

unioned_metrics as (
    select * from enablement_metric
    
    union all
    
    select * from adoption_metric
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name',
        'metric_category']) }} as unique_key,
        *
    from unioned_metrics
)

select *
from final
