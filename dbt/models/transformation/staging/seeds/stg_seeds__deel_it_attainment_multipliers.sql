-- stg_seeds__deel_it_attainment_multipliers

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['reporting_type']) }} as attainment_multiplier_id,
        reporting_type,
        attainment_multiplier
    from {{ ref('attainment_multipliers') }}

)

select * from final
