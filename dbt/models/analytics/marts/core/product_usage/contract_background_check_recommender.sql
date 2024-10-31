-- contract_background_check_recommender.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily', 'core', 'product_usage'],
  )
}}

with contracts as (
    select *
    from {{ ref('int_contracts') }}
),

bgc_types as (
    select
        cont.contract_id,
        concat('bgc_', item.third_party_name) as feature_name
    from
        contracts as cont
        inner join {{ ref('stg_deel_verifications__background_check_individual_item_prices') }} as pri
            on cont.country = pri.country_code
        inner join {{ ref('stg_deel_verifications__background_check_individual_items') }} as item
            on pri.check_individual_item_id = item.check_individual_item_id
),

bgc_spine as (
    select
        contract_id,
        feature_name
    from bgc_types

    union all

    select
        contract_id,
        'background_checks' as feature_name
    from contracts
),

bgc_adoption as (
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

bgc_orgs as (
    select
        bga.organization_id,
        boolor_agg(bgc.organization_id is not null) as org_request_bgc
    from
        {{ ref('stg_deel_verifications__background_check_accounts') }} as bga
        left join {{ ref('stg_deel_verifications__background_checks') }} as bgc
            on bgc.organization_id = bgc.organization_id
    group by 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['bgc_spine.contract_id', 'bgc_spine.feature_name']) }} as unique_key,
        bgc_spine.contract_id,
        bgc_spine.feature_name,
        bgc_adoption.contract_id is not null as is_feature_adopted,
        contracts.organization_id,
        contracts.is_active_now as is_contract_active_now,
        contracts.activated_at as contract_activated_at,
        contracts.contract_type_main,
        contracts.job_title,
        contracts.country as contract_country,
        contracts.created_at as contract_created_at,
        org.account_csm_segment as organization_segment,
        org.legal_entity_country_code as organization_country,
        org.industry as organization_industry,
        bgc_orgs.organization_id is not null as organization_has_bgc_account,
        coalesce(bgc_orgs.org_request_bgc, false) as has_organization_requested_bgc,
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
        bgc_spine
        left join bgc_adoption
            on
                bgc_spine.contract_id = bgc_adoption.contract_id
                and bgc_spine.feature_name = bgc_adoption.feature_name
        left join contracts
            on bgc_spine.contract_id = contracts.contract_id
        left join bgc_orgs
            on contracts.organization_id = bgc_orgs.organization_id
        left join {{ ref('base_organization') }} as org
            on contracts.organization_id = org.organization_id
        left join {{ ref('int_golden_deel') }} as gd
            on contracts.organization_id = gd.organization_id
)

select *
from final
