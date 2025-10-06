-- int_sales_crediting_bookings_pre_audit.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

-- we will add historical data in here 
with final as (
    select
        b.*,
        om.crediting_owner_manager,
        om.crediting_owner_name,
        om.crediting_owner_email,
        om.crediting_owner_job_title
    from {{ ref('int_sales_crediting_bookings_live') }} as b

        left join {{ ref('int_sales_crediting_owner_meta') }} as om
            on
                b.crediting_owner_id = om.crediting_owner_id
                and b.current_date_crediting_date = om.partition_date
)

select * from final
