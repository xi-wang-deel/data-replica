-- int_contract_addon_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where date <= current_date()
),

contract_addons as ( -- import contract addon object contains date range start and end per profile/product
    select *
    from {{ ref('int_contract_addon_activation_dates') }}
    qualify row_number() over (partition by profile_id, contract_id, product_type, is_active, product_id order by activated_at desc) = 1
),

final as ( -- use date spine to create table with record per day that a contract addon was active
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'ca.contract_id', 'ca.product_id']) }} as unique_key,
        d.date as reporting_date,
        d.is_month_last_day_or_now,
        ca.organization_id,
        ca.profile_id,
        ca.contract_id,
        ca.product_id,
        'incubation' as business_unit, -- addons are always categorized as benefits
        'no_primary_product_attributed' as primary_product_code,
        ca.product_type,
        ca.service_type,
        ca.activated_at,
        ca.deactivated_at_clean as deactivated_at
    from
        date_base as d
        inner join contract_addons as ca
            on d.date between ca.activated_at and cast(ca.deactivated_at_clean as date)
            -- use both activation and deactivation date so that we have a record for each day active
    where ca.product_type is not null
)

select *
from final
