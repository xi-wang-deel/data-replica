--unified_adjustments.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with adjustments as (
    select * from {{ ref('int_adjustments') }}
),

contracts as (
    select * from {{ ref('int_contracts') }}
),

orgs as (
    select * from {{ ref('stg_deel_public__organizations') }}
),

-- Joining adjustment components with contracts and team
final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['a.adjustments_id', 'a.adjustment_amount', 'a.adjustment_at']) }} as unique_key,
        a.adjustments_id,
        a.contract_oid,
        a.organization_id,

        -- Strings
        a.contract_type,
        a.adjustment_status,
        a.adjustment_title,
        a.original_currency,
        a.adjustment_category_label,
        a.category_group_label,
        c.name as worker_name,
        o.extracted_legal_company_name as legal_company_name,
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
        left join contracts as c
            on a.contract_oid = c.contract_oid
        left join orgs as o
            on a.organization_id = o.organization_id
)

select * from final
