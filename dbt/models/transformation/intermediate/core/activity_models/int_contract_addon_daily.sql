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
),

business_unit_contract_mapping as ( -- import contract business unit mapping -- Todo: this may not be needed if we utilize 'benefits'
    select distinct
        contract_type_main,
        business_unit
    from {{ ref('business_unit_contract_mapping') }}
),

contract_addons as ( -- import contract addon object contains date range start and end per profile/product
    select *
    from {{ ref('int_contract_addon_activation_dates') }}
    where organization_id is not null
    qualify row_number() over (partition by profile_id, contract_id, product_type, is_active, product_id order by activated_at desc) = 1
),

final as ( -- use date spine to create table with record per day that a contract addon was active
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'ca.contract_id', 'ca.product_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        ca.organization_id,
        ca.profile_id,
        ca.contract_id,
        ca.product_id,
        'benefits' as business_unit, -- Todo: do we want to utilize business mapping at the contract level?
        ca.product_type,
        ca.service_type,
        ca.activated_at,
        ca.deactivated_at_clean as deactivated_at
    from
        date_base as d
        left join contract_addons as ca
            on d.date between ca.activated_at and ca.deactivated_at_clean::date
            -- use both activation and deactivation date so that we have a record for each day active
    where ca.product_type is not null
)

select *
from final
