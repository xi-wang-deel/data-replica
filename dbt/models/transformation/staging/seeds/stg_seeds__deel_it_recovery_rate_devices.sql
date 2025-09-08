-- stg_seeds__deel_it_recovery_rate_devices

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['rental_length','recovery_rate']) }} as unique_key,
        rental_length as rental_length_months,
        recovery_rate
    from {{ ref('recovery_rate_devices') }}

)

select * from final
