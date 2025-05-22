-- int_pdh_feature_documents_engagement.sql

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

feature_specific_logic_cte as (

    select
        organization_id,
        reporting_date,
        1 as metric_value
    from {{ ref('int_pdh_feature_documents_custom_documents') }}
    where is_observed

    union all

    select
        organization_id,
        reporting_date,
        1 as metric_value
    from {{ ref('int_pdh_feature_documents_entity_documents') }}
    where is_observed

    union all

    select
        organization_id,
        reporting_date,
        1 as metric_value
    from {{ ref('int_pdh_feature_documents_client_secure_vault') }}
    where is_observed

    union all

    select
        organization_id,
        reporting_date,
        1 as metric_value
    from {{ ref('int_pdh_feature_documents_worker_secure_vault') }}
    where is_observed

    union all

    select
        organization_id,
        reporting_date,
        1 as metric_value
    from {{ ref('int_pdh_feature_documents_secure_vault') }}
    where is_observed

    union all

    select
        organization_id,
        reporting_date,
        1 as metric_value
    from {{ ref('int_pdh_feature_documents_nda') }}
    where is_observed

    union all

    select
        organization_id,
        reporting_date,
        1 as metric_value
    from {{ ref('int_pdh_feature_documents_dpa') }}
    where is_observed
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(fs.metric_value) as metric_value
    from spine
        left join feature_specific_logic_cte as fs
            on
                spine.organization_id = fs.organization_id
                and spine.reporting_date = fs.reporting_date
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
        'count_documents_features_adopted' as metric_name,
        joined.metric_value::numeric(38, 6) as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'documents_engagement'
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
