-- fact_contracts_background_check_usage.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily', 'core', 'product_data_hub'],
  )
}}

with bgc_adoption as (
-- last record per contract for each bgc type (including bgc as an overall feature)
    select
        contract_id,
        feature_name
    from {{ ref('int_contract_features_daily') }}
    where
        (
            feature_name = 'background_checks'
            or contains(feature_name, 'bgc_')
        )
    qualify row_number() over (partition by contract_id, feature_name order by date desc) = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['bgc_spine.contract_oid', 'bgc_spine.bgc_type']) }} as unique_key,
        bgc_spine.contract_oid,
        bgc_spine.bgc_type,
        bgc_spine.bgc_name,
        bgc_adoption.contract_id is not null as is_feature_adopted,
        contracts.organization_id,
        contracts.is_active_now as is_contract_active_now,
        contracts.activated_at as contract_activated_at,
        contracts.contract_type_main,
        contracts.job_title,
        coalesce(contracts.employment_country, contracts.country) as contract_country,
        contracts.created_at as contract_created_at,
        org.account_csm_segment as organization_segment,
        org.legal_entity_country_code as organization_country,
        org.industry as organization_industry,
        org.org_has_bgc_account,
        org.has_org_requested_bgc,
        gd.points_feature_background_check > 0 as is_org_bgc_adopted,
        gd.points_product_gp,
        gd.points_product_eor,
        gd.points_product_peo,
        gd.points_product_ic,
        gd.points_product_ic_shielded,
        gd.points_product_eor_with_mobility,
        gd.feature_points as org_adopted_features,
        gd.engagement_points as org_adopted_engage_features,
        gd.integration_points as org_adopted_integrations
    from
        {{ ref('int_contracts_eligible_background_checks') }} as bgc_spine
        inner join {{ ref('int_contracts') }} as contracts
            on bgc_spine.contract_oid = contracts.contract_oid
        left join bgc_adoption
            on
                contracts.contract_id = bgc_adoption.contract_id
                and bgc_spine.bgc_type = bgc_adoption.feature_name
        left join {{ ref('base_organization') }} as org
            on contracts.organization_id = org.organization_id
        left join {{ ref('int_golden_deel') }} as gd
            on contracts.organization_id = gd.organization_id
    where contracts.activated_at is not null
)

select *
from final
