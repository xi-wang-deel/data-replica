-- stg_deel_public__teams

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}
-- To Do: Once refactored snapshot is ready, update staging file to pull refactored columns and refactored snapshot data.
-- To Do: Add .yaml file, documentation and testing


with final as (

    {%- set shield_ids = "(28804, 110111, 110113, 110116, 110293, 110447, 112149, 112592)" -%}

    select
        -- IDs
        id as team_id,
        companyid as company_id,
        organizationid as organization_id,
        ownerid as owner_id,
        debuglegalentityid as legal_entity_id,

        -- Strings
        name,
        country,
        picurl as pic_url,

        -- Numerics
        deelfeepercent as deel_fee_percent,
        invoicereviewdays,
        approvesrequired as approvers_required,

        -- Booleans
        isautopayenabled as is_auto_pay_enabled,
        iff(name ilike '%shield%' or id in {{ shield_ids }}, true, isdeelshield) as is_deel_shield,
        is_hris_approve_enabled,

        -- Dates

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        _fivetran_synced,

        -- Semi-structured data
        company

    from {{ source('deel_public', 'teams') }}
    where _fivetran_deleted = false
)

select *
from final
