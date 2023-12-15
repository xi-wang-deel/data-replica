-- int_contracts_termination_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

-- Todo: need to revisit contract termination logic with IC and EOR team
-- What model refactoring is completed and can be integrated with this model?
-- Do we have more contract termination data to add into this model?
-- How do we want to measure termination KPIs? Is it around when a termination happens, the process during an open termination, etc?

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

business_unit_contract_mapping as ( -- get all revenues records
    select *
    from {{ ref('business_unit_contract_mapping') }}
),

contract_terminations as ( -- union contract and EOR terminations into single CTE
    select
        c.organization_id,
        et.termination_id,
        c.contract_id,
        c.contract_oid,
        ec.eor_contract_id,
        c.contract_type,
        c.contract_type_main,
        et.type,
        et.is_addressable,
        null as is_shielded,
        et.created_at::date as created_date,
        et.end_date::date as end_date
    from
        {{ ref('int_eor_termination_flows') }} as et
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on et.eor_contract_id = ec.eor_contract_id
        inner join {{ ref('int_contracts') }} as c
            on ec.contract_id = c.contract_id
    where
        et.status = 'COMPLETED'
        and et.end_date is not null

    union all

    select
        c.organization_id,
        ct.contract_termination_id as termination_id,
        c.contract_id,
        c.contract_oid,
        null as eor_contract_id,
        c.contract_type,
        c.contract_type_main,
        'IC Termination' as type,
        ct.is_addressable,
        c.is_shielded,
        ct.created_at::date as created_date,
        c.completed_at::date as end_date
    from
        {{ ref('int_contract_terminations') }} as ct
        inner join {{ ref('int_contracts') }} as c
            on ct.contract_id = c.contract_id
    where c.completed_at is not null
),

final as ( -- use date spine to create a table with a record per termination on day of execution
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'ct.contract_oid', 'ct.termination_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        ct.*,
        bucm.business_unit,
        bucm.contract_type_main as product_type
    from
        date_base as d
        left join contract_terminations as ct
            on d.date = ct.end_date
            -- use end date as join key, a record represents a termination occurring on a given day for a given contract
        left join business_unit_contract_mapping as bucm
            on ct.contract_type = bucm.contract_type
)

select *
from final
