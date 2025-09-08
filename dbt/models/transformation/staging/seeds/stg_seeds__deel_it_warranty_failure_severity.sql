-- stg_seeds__deel_it_warranty_failure_severity

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        is_device,
        warranty_failure_severity
    from {{ ref('warranty_failure_severity') }}

)

select * from final
