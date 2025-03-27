-- int_pdh_feature_client_payment_automated_payments.sql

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

joined as (
    -- join the two previous CTEs together with the correct join condition
    -- This CTE should be at the organization_id | reporting_date grain
    select
        spine.reporting_date,
        spine.organization_id,
        iff(boolor_agg(abc.payment_method_type = 'pull') = true, 1, 0) as metric_result
    from spine
        left join {{ ref('int_auto_billing_configurations') }} as abc
            on
                spine.reporting_date >= abc.created_at and spine.reporting_date <= coalesce(abc.deleted_at, current_date)
                and spine.organization_id = abc.organization_id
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
        'count_orgs_w_automated_payments' as metric_name, 
        metric_result::numeric(38, 6) as metric_value, 
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'client_payment_automated_payments'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name',
        'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final
