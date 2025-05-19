-- int_pdh_feature_documents_client_secure_vault.sql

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
        coalesce(c_files.organization_id, prof.organization_id) as organization_id,
        p_files.created_at::date as created_date,
        count(distinct case when c_files.file_id is not null then p_files.file_id end) as count_client_sv_files
    from {{ ref('stg_deel_public__files') }} as p_files
        left join {{ ref('stg_deel_public__organization_secure_vault_files') }} as c_files
            on p_files.file_id = c_files.file_id
        left join {{ ref('stg_deel_public__hris_profile_secure_vault_files') }} as w_files
            on p_files.file_id = w_files.file_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as prof
            on w_files.hris_profile_id = prof.hris_profile_id
    where coalesce(c_files.organization_id, prof.organization_id) is not null
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        sum(coalesce(fs.count_client_sv_files, 0)) as metric_value
    from spine
        left join feature_specific_logic_cte as fs
            on
                spine.organization_id = fs.organization_id
                and spine.reporting_date >= fs.created_date
    where spine.total_contracts_active > 0
    group by all
),

adoption_metric as (
    -- define adoption metric here
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category, -- replace here metric category
        'count_client_sv_files' as metric_name, -- replace here metric name
        joined.metric_value::numeric(38, 6) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'documents_client_secure_vault'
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
