--int_adjustments.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}


with adjustments as (
    select * from {{ ref('stg_deel_adjustments__adjustments') }}
),

adjustment_categories as (
    select * from {{ ref('stg_deel_adjustments__categories') }}
),

category_groups as (
    select * from {{ ref('stg_deel_adjustments__category_groups') }}
),

payroll_event_adjustments as (
    select * from {{ ref('stg_deel_adjustments__payroll_event_adjustments') }}
),

-- Joining adjustment components together
final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['a.adjustments_id', 'a.adjustment_amount', 'a.adjustment_at']) }} as unique_key,
        a.adjustments_id,
        a.contract_oid,
        a.adjuster_profile_id,
        a.adjustment_category_id,
        ac.adjustment_category_group_id,
        ac.organization_id,
        pe.payroll_event_adjustment_id,
        -- Strings
        a.contract_type,
        a.adjustment_status,
        a.adjustment_title,
        a.adjuster_type,
        a.original_currency,
        ac.adjustment_category_label,
        cg.category_group_label,
        -- Numerics
        a.adjustment_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        a.created_at,
        a.updated_at,
        a.adjustment_at

        -- Semi structured data
    from adjustments as a
        left join adjustment_categories as ac
            on a.adjustment_category_id = ac.category_id
        left join category_groups as cg
            on ac.adjustment_category_group_id = cg.category_group_id
        left join payroll_event_adjustments as pe
            on a.adjustments_id = pe.adjustment_id
)

select * from final
