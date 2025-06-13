-- int_worker_addon_daily.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'core',
    tags = ['daily', 'core'],
    unique_key = 'unique_key',
    incremental_strategy = 'delete+insert',
    on_schema_change = 'sync_all_columns',
    enabled = false
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
    {% if is_incremental() %}
        where date >= (select max(reporting_date) from {{ this }})
    {% endif %}
),

profile_addons as ( -- import contract addon object contains date range start and end per profile/product
    select *
    from {{ ref('int_worker_addon_activation_dates') }}
    qualify row_number() over (partition by hris_profile_id, product_type, is_active, product_id order by activated_at desc) = 1
),

final as ( -- use date spine to create table with record per day that a contract addon was active
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'pa.hris_profile_id', 'pa.product_id']) }} as unique_key,
        d.date as reporting_date,
        d.is_month_last_day_or_now,
        pa.organization_id,
        pa.hris_profile_id,
        pa.product_id,
        'benefits' as business_unit,
        pa.product_type,
        pa.service_type,
        pa.activated_at,
        pa.deactivated_at_clean as deactivated_at
    from
        date_base as d
        left join profile_addons as pa
            on d.date between pa.activated_at and cast(pa.deactivated_at_clean as date)
            -- use both activation and deactivation date so that we have a record for each day active
    where pa.product_type is not null
)

select *
from final
