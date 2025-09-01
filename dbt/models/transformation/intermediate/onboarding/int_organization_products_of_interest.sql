--int_organization_products_of_interest.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['hourly', 'onboarding']
  )
}}

with
stg_products_of_interest as (
    select
        organization_id,
        product_name
    from {{ ref('stg_deel_public__organization_products_of_interests') }}
),

stg_intents as (
    select
        organization_id::varchar as organization_id,
        intent_value
    from {{ ref('stg_deel_public__organization_product_of_interest_intents') }}
    where product = 'DEEL_HR'
    qualify row_number() over (partition by organization_id, product order by updated_at desc) = 1
),

interest_agg as (
    select
        organization_id,
        listagg(product_name, ', ') as interest_products,
        boolor_agg(product_name = 'DEEL_HR') as has_hr_interest_from_products,
        boolor_agg(product_name = 'CONTRACTOR_MANAGEMENT') as has_interest_in_ic_at_signup,
        boolor_agg(product_name = 'EMPLOYER_OF_RECORD') as has_interest_in_eor_at_signup,
        boolor_agg(product_name = 'GLOBAL_PAYROLL') as has_interest_in_gp_at_signup,
        boolor_agg(product_name = 'DEEL_ENGAGE') as has_interest_in_deel_engage_at_signup,
        boolor_agg(product_name = 'PEO') as has_interest_in_peo_at_signup
    from stg_products_of_interest
    group by
        organization_id
),

final as (
    select
        coalesce(agg.organization_id, i.organization_id) as organization_id,
        agg.interest_products,
        coalesce(agg.has_hr_interest_from_products, false) or coalesce(i.intent_value = 'interested', false) as has_interest_in_deel_hr_at_signup,
        agg.has_interest_in_ic_at_signup,
        agg.has_interest_in_eor_at_signup,
        agg.has_interest_in_gp_at_signup,
        agg.has_interest_in_deel_engage_at_signup,
        agg.has_interest_in_peo_at_signup
    from interest_agg as agg
        full outer join stg_intents as i
            on agg.organization_id = i.organization_id
)

select *
from final
