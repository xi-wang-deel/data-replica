-- int_deel_country_product_availability.sql
{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['core', 'product_data_hub']
  )
}}

with final as (
    select
        cpe.country as country_full_name,
        {{ get_country_code('cpe.country') }} as country_code,
        case
            when cpe.is_eor_available = 'N/A' or cpe.is_eor_available = '' then false
            when cpe.is_eor_available ilike 'no%' then false
            when cpe.is_eor_available ilike 'yes%' then true
        end as is_eor_available,
        case
            when cpe.is_ic_available = 'N/A' or cpe.is_ic_available = '' then false
            when cpe.is_ic_available ilike 'no%' then false
            when cpe.is_ic_available ilike 'yes%' then true
        end as is_ic_available,
        case
            when cpe.is_cor_available = 'N/A' or cpe.is_cor_available = '' then false
            when cpe.is_cor_available ilike 'no%' then false
            when cpe.is_cor_available ilike 'yes%' then true
        end as is_cor_available,
        case
            when cpe.is_gp_avaliable = 'N/A' or cpe.is_gp_avaliable = '' then false
            when cpe.is_gp_avaliable ilike 'no%' then false
            when cpe.is_gp_avaliable ilike 'yes%' then true
        end as is_gp_avaliable,
        case
            when cpe.can_deel_make_payments_behalf_of_gp_clients = 'N/A' or cpe.can_deel_make_payments_behalf_of_gp_clients = '' then false
            when cpe.can_deel_make_payments_behalf_of_gp_clients ilike 'no%' then false
            when cpe.can_deel_make_payments_behalf_of_gp_clients ilike 'yes%' then true
        end as can_deel_make_payments_behalf_of_gp_clients,
        case
            when cpe.is_payroll_connect_available = 'N/A' or cpe.is_payroll_connect_available = '' then false
            when cpe.is_payroll_connect_available ilike 'no%' then false
            when cpe.is_payroll_connect_available ilike 'yes%' then true
        end as is_payroll_connect_available,
        case
            when cpe.is_deel_immigration_supported = 'N/A' or cpe.is_deel_immigration_supported = '' then false
            when cpe.is_deel_immigration_supported ilike 'no%' then false
            when cpe.is_deel_immigration_supported ilike 'yes%' then true
        end as is_deel_immigration_supported,
        case
            when cpe.count_of_deel_entities = 'N/A' or cpe.count_of_deel_entities = '' then false
            else cpe.count_of_deel_entities::int
        end as count_of_deel_entities,
        cpe.time_when_deel_eor_will_be_available as time_when_deel_eor_will_be_available,
        cpe.extracted_at as extracted_at
    from {{ ref('stg_deel_wiki__deel_country_product_availability') }} as cpe
)

select * from final
