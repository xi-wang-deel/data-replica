-- int_contract_migrations_daily.sql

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

business_unit_contract_mapping as ( -- import contract business unit mapping
    select distinct
        contract_type_main,
        business_unit
    from {{ ref('business_unit_contract_mapping') }}
),

eor_gp_migrations as ( -- import eor contracts with migration info present
    select
        ec.organization_id,
        ec.eor_contract_id,
        ec.contract_id,
        ec.contract_oid,
        bucm.business_unit,
        'eor_to_gp' as migration_type,
        ec.migrated_to_gp_at::date as migration_date
    from
        {{ ref('int_eor_contracts') }} as ec
        left join {{ ref('stg_deel_public__contract') }} as c --  -- Todo: add business unit join - maybe not needed unless we have other migrations
            on ec.contract_id = c.contract_id
        left join business_unit_contract_mapping as bucm
            on bucm.contract_type_main = c.contract_type_main
    where was_migrated_to_gp = true
),

final as ( -- use date spine to create a table with a record per contract on day of migration
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'egm.contract_id', 'egm.migration_type', 'egm.business_unit' ]) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        egm.organization_id,
        egm.eor_contract_id,
        egm.contract_id,
        egm.contract_oid,
        egm.business_unit,
        egm.migration_type,
        egm.migration_date
    from
        date_base as d
        left join eor_gp_migrations as egm
            on d.date = egm.migration_date
            -- use migration date for a single record on the day the contract was migrated
)

select *
from final
