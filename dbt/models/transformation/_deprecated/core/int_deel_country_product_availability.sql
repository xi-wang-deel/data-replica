-- int_deel_country_product_availability.sql
{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
    enabled = false
  )
}}

with final as (
    select
        country as country_full_name,
        country_code,
        iff(is_eor_available ilike 'yes%', true, false) as is_eor_available,
        iff(is_ic_available ilike 'yes%', true, false) as is_ic_available,
        iff(is_cor_available ilike 'yes%', true, false) as is_cor_available,
        iff(is_gp_available ilike 'yes%', true, false) as is_gp_available,
        iff(can_deel_make_payments_behalf_of_gp_clients ilike 'yes%', true, false) as can_deel_make_payments_behalf_of_gp_clients,
        iff(is_payroll_connect_available ilike 'yes%', true, false) as is_payroll_connect_available,
        iff(is_deel_immigration_supported ilike 'yes%', true, false) as is_deel_immigration_supported,
        iff(count_of_deel_entities ilike 'N/A%' or count_of_deel_entities = '', null, count_of_deel_entities::int) as count_of_deel_entities,
        time_when_deel_eor_will_be_available,
        extracted_at
    from {{ ref('stg_deel_wiki__deel_country_product_availability') }}
)

select * from final
