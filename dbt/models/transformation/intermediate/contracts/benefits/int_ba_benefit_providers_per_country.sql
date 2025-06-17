-- int_ba_benefit_providers_per_country.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['daily', 'eor']
) }}


with entities_and_providers as (

    select
        le.legal_entity_id,
        le.name as legal_entity_name,
        le.country_code,
        c.name as country_name,
        case
            when p.benefit_provider_name like '%Unisure%' then 'Unisure'
            else p.benefit_provider_name
        end as benefit_provider_name,
        p.benefit_type,
        replace(upper(b.name), ' ', '_') as benefit_name,
        eor.is_internal
    from {{ ref('stg_deel_public__legal_entities') }} as le
        left join {{ ref('stg_deel_benefits__benefit_providers') }} as p
            on le.legal_entity_id = p.legal_entity_id
        left join {{ ref('stg_deel_benefits__benefits') }} as b
            on p.benefit_id = b.benefit_id
        left join {{ ref('stg_seeds_countries') }} as c
            on le.country_code = c.alpha_2
        inner join {{ ref('stg_deel_public_eor__eors') }} as eor
            on le.legal_entity_id = eor.legal_entity_id
    where
        p.is_active
        and not p.is_visible_to_admin_only
        and p.deleted_at is null

),

country_counts as (

    select
        benefit_provider_name,
        count(distinct country_code) as country_count
    from entities_and_providers
    group by 1

),

final as (

    select
        ep.legal_entity_id,
        ep.legal_entity_name,
        ep.country_code,
        ep.country_name,
        ep.is_internal,
        {{ sorted_list( "case when cc.country_count > 1
                         and (ep.benefit_type = 'HEALTHCARE' or ep.benefit_name = 'HEALTHCARE')
                         then ep.benefit_provider_name end" ) }} as global_providers_health,
        {{ sorted_list( "case when cc.country_count > 1
                         and (ep.benefit_type = 'LIFE_INSURANCE' or ep.benefit_name = 'LIFE_INSURANCE')
                         then ep.benefit_provider_name end" ) }} as global_providers_life,
        {{ sorted_list( "case when cc.country_count > 1
                         and (ep.benefit_type = 'MEAL_VOUCHER' or ep.benefit_name = 'MEAL_VOUCHER')
                         then ep.benefit_provider_name end" ) }} as global_providers_meal_voucher,
        {{ sorted_list( "case when cc.country_count > 1
                         and (ep.benefit_type = 'PENSION' or ep.benefit_name = 'PENSION')
                         then ep.benefit_provider_name end" ) }} as global_providers_pension,
        {{ sorted_list( "case when cc.country_count > 1
                         and (ep.benefit_type = 'FERTILITY' or ep.benefit_name = 'FERTILITY')
                         then ep.benefit_provider_name end" ) }} as global_providers_fertility,
        {{ sorted_list( "case when cc.country_count > 1
                         and (ep.benefit_type = 'MENTAL_HEALTH' or ep.benefit_name = 'MENTAL_HEALTH')
                         then ep.benefit_provider_name end" ) }} as global_providers_mental_health,
        {{ sorted_list( "case when cc.country_count = 1
                         and (ep.benefit_type = 'HEALTHCARE' or ep.benefit_name = 'HEALTHCARE')
                         then ep.benefit_provider_name end" ) }} as local_providers_health,
        {{ sorted_list( "case when cc.country_count = 1
                         and (ep.benefit_type = 'LIFE_INSURANCE' or ep.benefit_name = 'LIFE_INSURANCE')
                         then ep.benefit_provider_name end" ) }} as local_providers_life,
        {{ sorted_list( "case when cc.country_count = 1
                         and (ep.benefit_type = 'MEAL_VOUCHER' or ep.benefit_name = 'MEAL_VOUCHER')
                         then ep.benefit_provider_name end" ) }} as local_providers_meal_voucher,
        {{ sorted_list( "case when cc.country_count = 1
                         and (ep.benefit_type = 'PENSION' or ep.benefit_name = 'PENSION')
                         then ep.benefit_provider_name end" ) }} as local_providers_pension,
        {{ sorted_list( "case when cc.country_count = 1
                         and (ep.benefit_type = 'FERTILITY' or ep.benefit_name = 'FERTILITY')
                         then ep.benefit_provider_name end" ) }} as local_providers_fertility,
        {{ sorted_list( "case when cc.country_count = 1
                         and (ep.benefit_type = 'MENTAL_HEALTH' or ep.benefit_name = 'MENTAL_HEALTH')
                         then ep.benefit_provider_name end" ) }} as local_providers_mental_health
    from entities_and_providers as ep
        left join country_counts as cc
            on ep.benefit_provider_name = cc.benefit_provider_name
    group by all

)

select *
from final
