-- int_deel_it_contracts_base

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with contracts as (
    select
        id as contract_id,
        organization_id,
        contract_type,
        main_item_id,
        rental_term,
        created_at,
        created_date
    from {{ ref('stg_deel_it_public__contracts') }}
),

organizations as (
    select
        id as organization_id,
        name as organization_name,
        status as organization_status
    from {{ ref('stg_deel_it_public__organizations') }}
),

deel_organizations as (
    select
        hofy_organization_id as organization_id,
        organization_id as deel_organization_id
    from {{ ref('int_deel_it_hofy_deel_org_mappings') }}
),

items as (
    select
        id as item_id,
        assigned_user_id as current_user_id
    from {{ ref('stg_deel_it_public__items') }}
),

final as (
    select
        c.contract_id,
        c.organization_id,
        d.deel_organization_id,
        c.contract_type,
        c.main_item_id,
        c.rental_term,
        c.created_at,
        c.created_date,
        o.organization_name,
        o.organization_status,
        i.current_user_id
    from contracts as c
        left join organizations as o
            on c.organization_id = o.organization_id
        left join items as i
            on c.main_item_id = i.item_id
        left join deel_organizations as d
            on c.organization_id = d.organization_id
)

select * from final
