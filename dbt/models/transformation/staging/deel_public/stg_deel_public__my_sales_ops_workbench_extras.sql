-- stg_deel_public__my_sales_ops_workbench_extras

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (

    select
        id as my_sales_ops_workbench_extra_id,
        credit_id,
        source_id,

        lower(source) as my_sales_source,
        lower(source_type) as source_type,

        created_at,
        updated_at,

        meta_data

    from {{ source('deel_public', 'my_sales_ops_workbench_extras') }}
    where _fivetran_deleted = false

)

select *
from final
