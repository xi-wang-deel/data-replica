-- stg_seeds__deel_it_attainment_billing_uplifts

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['payment_schema', 'initial_term']) }} as attainment_billing_uplift_id,
        payment_schema,
        initial_term,
        attainment_billing_uplift
    from {{ ref('attainment_billing_uplifts') }}

)

select * from final
