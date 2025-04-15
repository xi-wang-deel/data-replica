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

daily_profile_spine as (
    select
        iac.date::date as date,
        iac.worker_profile_id as profile_id,
        iac.organization_id
    from {{ ref('int_contract_activity_daily') }} as iac
    where
        iac.worker_profile_id is not null
        and iac.organization_id is not null
    group by all
),

profiles_w_documents_engagement as (
    select
        de.last_engagement_date::date as start_date,
        dateadd('day', 180, de.last_engagement_date)::date as end_date, -- measuring occurrence as instance in time
        de.profile_id as profile_id,
        c.organization_id
    from
        (
            -- submissions
            select
                profile_id,
                updated_at::date as last_engagement_date
            from {{ ref('stg_deel_public__worker_document_submissions') }}

            union all
            -- signatures
            select
                profile_id,
                sign_date_time::date as last_engagement_date
            from {{ ref('stg_deel_public__worker_document_signatures') }}

            union all
            -- acknowledgements
            select
                profile_id,
                acknowledgement_date_time::date as last_engagement_date
            from {{ ref('stg_deel_public__worker_document_acknowledgements') }}
        ) as de
        inner join {{ ref('int_contracts') }} as c
            on
                de.profile_id = c.worker_profile_id
),

daily_profiles_w_documents_engagement as (
    select
        daily_profile_spine.date as reporting_date,
        daily_profile_spine.organization_id,
        daily_profile_spine.profile_id
    from daily_profile_spine
        inner join profiles_w_documents_engagement as pwde
            on
                daily_profile_spine.date between pwde.start_date and pwde.end_date
                and daily_profile_spine.organization_id = pwde.organization_id
                and daily_profile_spine.profile_id = pwde.profile_id
    group by all
),


joined as (
    -- Aggregate document engagement per org
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct dpwde.profile_id) as count_profiles_w_documents_engagements_last_180d,
        spine.profiles_with_contract_active
    from spine
        left join daily_profiles_w_documents_engagement as dpwde
            on
                spine.organization_id = dpwde.organization_id
                and spine.reporting_date = dpwde.reporting_date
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
        'pct_profiles_w_documents_engagements_last_180d' as metric_name,
        round(coalesce(joined.count_profiles_w_documents_engagements_last_180d, 0) / nullif(joined.profiles_with_contract_active, 0), 2)
            as metric_value,
        case
            when metric_value != 0 and metric_value < .02 then 'early_adoption'
            when metric_value >= .02 then 'adopted'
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
