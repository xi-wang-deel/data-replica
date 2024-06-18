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

test_profiles as (
    select distinct test_profile_id
    from {{ ref('stg_test_profiles') }}
),

adjustment_categories as (
    select * from {{ ref('stg_deel_adjustments__categories') }}
),

category_groups as (
    select * from {{ ref('stg_deel_adjustments__category_groups') }}
),

payroll_event_adjustments as (
    select * from {{ ref('stg_deel_adjustments__payroll_event_adjustments') }}
    qualify row_number() over (partition by adjustment_id order by created_at desc) = 1
),

organizations as (
    select * from {{ ref('int_contracts') }}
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
        o.organization_id,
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
        inner join organizations as o
            on a.contract_oid = o.contract_oid
        left join test_profiles as t
            on a.adjuster_profile_id = t.test_profile_id
    -- filter out test profiles
    where t.test_profile_id is null
)

select * from final
