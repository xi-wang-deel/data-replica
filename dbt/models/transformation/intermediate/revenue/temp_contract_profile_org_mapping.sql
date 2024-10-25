-- temp_contract_profile_org_mapping.sql

{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['daily', 'core']
  )
}}

-- todo: DELETE this model - do NOT update or utilize this model in downstream models

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
),

business_unit_contract_mapping as (
    select distinct
        contract_type_main,
        business_unit
    from {{ ref('business_unit_contract_mapping') }}
),

contract_activation_details as ( -- import contract details for activation and deactivation date range
    select
        ad.contract_oid,
        ad.contract_id,
        c.client_profile_id,
        c.client_legal_entity_id,
        c.contractor_profile_id,
        bt.organization_id,
        c.contract_type_main,
        ad.contract_type_group,
        scs.contract_id is not null as is_shielded,
        eor.is_internal,
        ad.activated_at,
        ad.deactivated_at,
        count(bt.organization_id) over (partition by c.contractor_profile_id) as org_count_per_profile
    from {{ ref('int_contract_milestone_dates') }} as ad
        left join {{ ref('stg_deel_public__contract') }} as c
            on ad.contract_oid = c.contract_oid
        left join {{ ref('base_team') }} as bt
            on c.team_id = bt.team_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as scs
            on c.contract_id = scs.contract_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public_eor__eors') }} as eor
            on ec.eor_id = eor.eor_id
),

final as ( -- use date spine to build out table that contains a record per day a contract was active
    select
        {{ dbt_utils.generate_surrogate_key(['c.contract_oid', 'c.contract_id', 'd.date']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        c.contract_oid,
        c.contract_id,
        c.client_profile_id,
        c.client_legal_entity_id,
        c.contractor_profile_id,
        c.organization_id,
        c.is_shielded,
        c.is_internal,
        c.contract_type_group,
        c.contract_type_main as product_type,
        bucm.business_unit,
        c.activated_at,
        c.deactivated_at,
        c.org_count_per_profile
    from date_base as d
        left join contract_activation_details as c
            on d.date between date(c.activated_at) and coalesce(date(c.deactivated_at), current_date())
            -- use both activation and deactivation date so that we have a record for each day active
        left join business_unit_contract_mapping as bucm
            on c.contract_type_main = bucm.contract_type_main
)

select *
from final
