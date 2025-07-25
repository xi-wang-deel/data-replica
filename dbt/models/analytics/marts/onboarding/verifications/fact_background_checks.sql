-- fact_background_checks

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with final as (
    select

        -- Core
        bc.background_check_id,
        fc.contract_id,
        fc.created_at as contract_created_at,
        datediff(minutes, bc.requested_at, bc.completed_at) as minutes_to_complete,
        datediff(minutes, fc.created_at, bc.created_at) as minutes_since_contract_creation,
        case
            when datediff(minutes, fc.created_at, bc.created_at) < 43200 then 'below 30 days'
            else 'above 30 days'
        end as grouped_time_since_contract_creation,

        -- Ids
        bc.contract_oid,
        bc.applicant_id,
        bc.requester_id,
        bc.background_check_account_id,
        bc.organization_id,
        bc.invoicing_legal_entity_id,
        bc.invoicing_team_id,
        bc.check_individual_item_id,
        bc.package_id,
        bc.public_id,

        -- Dimensions
        bc.name as requested_check,
        bc.status,
        bc.kind,
        bc.candidate_country,
        bc.third_party_status,
        bc.result,

        -- Individual Item Dimensions
        items.name as individual_item_name,
        items.third_party_name as individual_item_third_party_name,
        items.provider as individual_item_provider,
        prices.country_code as individual_item_country_code,
        prices.price as individual_item_price,

        -- Package Dimensions
        package.name as package_name,
        package.provider as package_provider,
        package.custom_price as package_custom_price,

        -- Booleans
        coalesce(bc.contract_oid is null and bc.invoicing_legal_entity_id is not null, false) as is_standalone,

        -- Timestamps
        bc.requested_at,
        bc.completed_at,
        bc.approved_at,
        bc.created_at,
        bc.updated_at
    from
        {{ ref('stg_deel_verifications__background_checks') }} as bc
        left join {{ ref('stg_deel_verifications__background_check_individual_items') }} as items
            on bc.check_individual_item_id = items.check_individual_item_id
        left join {{ ref('stg_deel_verifications__background_check_individual_item_prices') }} as prices
            on
                bc.check_individual_item_id = prices.check_individual_item_id
                and bc.candidate_country = prices.country_code
        left join {{ ref('stg_deel_verifications__background_check_packages') }} as package
            on bc.package_id = package.package_id
        left join {{ ref('int_contracts') }} as fc
            on bc.contract_oid = fc.contract_oid
)

select * from final
